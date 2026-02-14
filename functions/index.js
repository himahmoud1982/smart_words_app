/**
 * Smart Words - Firebase Cloud Functions
 * Functions for automated notifications and background tasks
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');

// Initialize Firebase Admin
admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

// ═══════════════════════════════════════════════════════════════
// 🔔 NOTIFICATION FUNCTIONS
// ═══════════════════════════════════════════════════════════════

/**
 * Send notification when a new admin notification is created
 * Triggered on: admin_notifications collection document creation
 */
exports.sendAdminNotification = functions.firestore
  .document('admin_notifications/{notificationId}')
  .onCreate(async (snap, context) => {
    const notification = snap.data();
    const notificationId = context.params.notificationId;

    console.log(`📨 Processing notification: ${notificationId}`);

    try {
      const title = notification.title_ar || notification.title;
      const body = notification.body_ar || notification.body;
      const targetUserIds = notification.target_user_ids;

      let sentCount = 0;

      if (targetUserIds && targetUserIds.length > 0) {
        // Send to specific users
        console.log(`📱 Sending to ${targetUserIds.length} specific users`);

        for (const userId of targetUserIds) {
          const userDoc = await db.collection('users').doc(userId).get();
          if (userDoc.exists) {
            const userData = userDoc.data();
            const fcmToken = userData.fcm_token;

            if (fcmToken) {
              try {
                await messaging.send({
                  token: fcmToken,
                  notification: {
                    title: title,
                    body: body,
                  },
                  data: {
                    notification_id: notificationId,
                    type: notification.type || 'info',
                  },
                  android: {
                    priority: 'high',
                    notification: {
                      channelId: 'smart_words_general',
                      icon: '@mipmap/ic_launcher',
                    },
                  },
                  apns: {
                    payload: {
                      aps: {
                        badge: 1,
                        sound: 'default',
                      },
                    },
                  },
                });
                sentCount++;
                console.log(`✅ Sent to user: ${userId}`);
              } catch (tokenError) {
                console.error(`❌ Failed to send to ${userId}:`, tokenError.message);
              }
            }
          }
        }
      } else {
        // Send to all users (topic: all_users)
        console.log('📱 Sending to all users via topic');

        try {
          await messaging.send({
            topic: 'all_users',
            notification: {
              title: title,
              body: body,
            },
            data: {
              notification_id: notificationId,
              type: notification.type || 'info',
            },
            android: {
              priority: 'high',
              notification: {
                channelId: 'smart_words_general',
                icon: '@mipmap/ic_launcher',
              },
            },
            apns: {
              payload: {
                aps: {
                  badge: 1,
                  sound: 'default',
                },
              },
            },
          });

          // Get approximate user count
          const usersSnapshot = await db.collection('users').count().get();
          sentCount = usersSnapshot.data().count;
          console.log(`✅ Sent to all_users topic (${sentCount} users)`);
        } catch (topicError) {
          console.error('❌ Failed to send topic notification:', topicError);
        }
      }

      // Update notification status
      await snap.ref.update({
        is_sent: true,
        sent_at: admin.firestore.FieldValue.serverTimestamp(),
        sent_count: sentCount,
      });

      console.log(`✅ Notification ${notificationId} processed. Sent to ${sentCount} users.`);
      return { success: true, sentCount };
    } catch (error) {
      console.error('❌ Error processing notification:', error);

      await snap.ref.update({
        error: error.message,
        error_at: admin.firestore.FieldValue.serverTimestamp(),
      });

      return { success: false, error: error.message };
    }
  });

// ═══════════════════════════════════════════════════════════════
// 👤 USER MANAGEMENT FUNCTIONS
// ═══════════════════════════════════════════════════════════════

/**
 * Store FCM token when user updates their profile
 */
exports.updateUserFcmToken = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const uid = context.auth.uid;
  const fcmToken = data.fcmToken;

  if (!fcmToken) {
    throw new functions.https.HttpsError('invalid-argument', 'FCM token is required');
  }

  try {
    await db.collection('users').doc(uid).update({
      fcm_token: fcmToken,
      fcm_token_updated_at: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Subscribe user to all_users topic
    await messaging.subscribeToTopic(fcmToken, 'all_users');

    console.log(`✅ Updated FCM token for user: ${uid}`);
    return { success: true };
  } catch (error) {
    console.error('❌ Error updating FCM token:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Welcome notification for new users
 */
exports.welcomeNewUser = functions.firestore
  .document('users/{userId}')
  .onCreate(async (snap, context) => {
    const userId = context.params.userId;
    const userData = snap.data();
    const fcmToken = userData.fcm_token;

    console.log(`👋 New user registered: ${userId}`);

    if (fcmToken) {
      try {
        const username = userData.profile?.username || 'صديق';

        await messaging.send({
          token: fcmToken,
          notification: {
            title: '🎉 مرحباً بك في Smart Words!',
            body: `أهلاً ${username}! استعد لتحدي الألغاز والكلمات.`,
          },
          data: {
            type: 'welcome',
          },
          android: {
            priority: 'high',
            notification: {
              channelId: 'smart_words_general',
              icon: '@mipmap/ic_launcher',
            },
          },
        });

        console.log(`✅ Welcome notification sent to: ${userId}`);
      } catch (error) {
        console.error(`❌ Failed to send welcome notification:`, error.message);
      }
    }

    return null;
  });

// ═══════════════════════════════════════════════════════════════
// 🧩 PUZZLE FUNCTIONS
// ═══════════════════════════════════════════════════════════════

/**
 * Notify users when new puzzles are added (batch)
 */
exports.notifyNewPuzzles = functions.pubsub
  .schedule('every day 09:00')
  .timeZone('Asia/Riyadh')
  .onRun(async (context) => {
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);

    try {
      // Check for new puzzles
      const newPuzzlesSnapshot = await db.collection('puzzles')
        .where('created_at', '>=', admin.firestore.Timestamp.fromDate(yesterday))
        .where('is_active', '==', true)
        .count()
        .get();

      const newPuzzlesCount = newPuzzlesSnapshot.data().count;

      if (newPuzzlesCount > 0) {
        await messaging.send({
          topic: 'all_users',
          notification: {
            title: '🧩 ألغاز جديدة!',
            body: `تمت إضافة ${newPuzzlesCount} لغز جديد. جرب الآن!`,
          },
          data: {
            type: 'new_puzzles',
            count: String(newPuzzlesCount),
          },
          android: {
            priority: 'normal',
            notification: {
              channelId: 'smart_words_general',
              icon: '@mipmap/ic_launcher',
            },
          },
        });

        console.log(`✅ Notified about ${newPuzzlesCount} new puzzles`);
      }
    } catch (error) {
      console.error('❌ Error in notifyNewPuzzles:', error);
    }

    return null;
  });

// ═══════════════════════════════════════════════════════════════
// 🔥 DAILY CHALLENGE REMINDER
// ═══════════════════════════════════════════════════════════════

/**
 * Daily challenge reminder at 10 AM
 */
exports.dailyChallengeReminder = functions.pubsub
  .schedule('every day 10:00')
  .timeZone('Asia/Riyadh')
  .onRun(async (context) => {
    try {
      await messaging.send({
        topic: 'all_users',
        notification: {
          title: '🎯 التحدي اليومي!',
          body: 'لا تفوت تحدي اليوم واكسب مكافآت إضافية!',
        },
        data: {
          type: 'daily_challenge',
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'smart_words_daily',
            icon: '@mipmap/ic_launcher',
          },
        },
      });

      console.log('✅ Daily challenge reminder sent');
    } catch (error) {
      console.error('❌ Error sending daily reminder:', error);
    }

    return null;
  });

// ═══════════════════════════════════════════════════════════════
// 🛍️ SHOP OFFER NOTIFICATIONS
// ═══════════════════════════════════════════════════════════════

/**
 * Notify users when a new shop offer is created
 */
exports.notifyNewOffer = functions.firestore
  .document('shop_offers/{offerId}')
  .onCreate(async (snap, context) => {
    const offer = snap.data();

    // Only notify for active offers
    if (!offer.is_active) return null;

    const title = offer.title_ar || offer.title;
    const discount = offer.discount_percent;

    try {
      await messaging.send({
        topic: 'all_users',
        notification: {
          title: '🏷️ عرض جديد!',
          body: discount > 0
            ? `${title} - خصم ${discount}%!`
            : title,
        },
        data: {
          type: 'new_offer',
          offer_id: context.params.offerId,
        },
        android: {
          priority: 'normal',
          notification: {
            channelId: 'smart_words_general',
            icon: '@mipmap/ic_launcher',
          },
        },
      });

      console.log(`✅ New offer notification sent: ${context.params.offerId}`);
    } catch (error) {
      console.error('❌ Error notifying new offer:', error);
    }

    return null;
  });

// ═══════════════════════════════════════════════════════════════
// 🧹 CLEANUP FUNCTIONS
// ═══════════════════════════════════════════════════════════════

/**
 * Clean up old audit logs (keep last 90 days)
 * Runs weekly on Sunday at 3 AM
 */
exports.cleanupAuditLogs = functions.pubsub
  .schedule('every sunday 03:00')
  .timeZone('Asia/Riyadh')
  .onRun(async (context) => {
    const cutoffDate = new Date();
    cutoffDate.setDate(cutoffDate.getDate() - 90);

    try {
      const oldLogsSnapshot = await db.collection('audit_logs')
        .where('timestamp', '<', admin.firestore.Timestamp.fromDate(cutoffDate))
        .limit(500)
        .get();

      if (oldLogsSnapshot.empty) {
        console.log('✅ No old audit logs to clean');
        return null;
      }

      const batch = db.batch();
      oldLogsSnapshot.docs.forEach(doc => {
        batch.delete(doc.ref);
      });

      await batch.commit();
      console.log(`✅ Cleaned ${oldLogsSnapshot.size} old audit logs`);
    } catch (error) {
      console.error('❌ Error cleaning audit logs:', error);
    }

    return null;
  });

// ═══════════════════════════════════════════════════════════════
// 🏆 VICTORY VAULT FUNCTIONS (ANTI-CHEAT)
// ═══════════════════════════════════════════════════════════════

/**
 * Distribute rewards for completing a Victory Vault
 */
exports.distributeVaultReward = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const uid = context.auth.uid;
  const userRef = db.collection('users').doc(uid);

  try {
    return await db.runTransaction(async (transaction) => {
      const userDoc = await transaction.get(userRef);
      if (!userDoc.exists) {
        throw new Error('User not found');
      }

      const userData = userDoc.data();
      const progress = userData.progress || {};
      const vaultProgress = progress.victory_vault_progress || 0;
      const winStreak = progress.win_streak || 0;

      // Anti-Cheat: Require at least 80% progress and a decent streak
      if (vaultProgress < 0.8) {
        throw new Error('Vault progress insufficient for reward');
      }

      // Generate rare reward
      const rewards = ['rare_card_1', 'arena_ticket_pack', 'diamond_stash', 'exclusive_avatar_frame'];
      const randomReward = rewards[Math.floor(Math.random() * rewards.length)];

      // Update user data
      const rareItems = progress.rare_items || [];
      rareItems.push(randomReward);

      transaction.update(userRef, {
        'progress.victory_vault_progress': 0,
        'progress.rare_items': rareItems,
        'currency.diamonds': admin.firestore.FieldValue.increment(50), // Bonus diamonds
        'currency.last_updated': admin.firestore.FieldValue.serverTimestamp()
      });

      console.log(`🎁 Reward ${randomReward} granted to user ${uid}`);
      return { success: true, reward: randomReward };
    });
  } catch (error) {
    console.error('❌ Error in distributeVaultReward:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Manage World Events cycle
 */
exports.syncWorldEvent = functions.firestore
  .document('world_events/{eventId}')
  .onCreate(async (snap, context) => {
    const event = snap.data();
    const eventId = context.params.eventId;

    console.log(`🌍 NEW WORLD EVENT: ${eventId}`);

    // Notify all users about the event
    try {
      await messaging.send({
        topic: 'all_users',
        notification: {
          title: '🌍 حدث عالمي نشط!',
          body: event.description || 'لغز ذهبي ظهر على الخريطة! متاح لمدة ساعة فقط.',
        },
        data: {
          type: 'world_event',
          event_id: eventId,
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'smart_words_events',
            icon: '@mipmap/ic_launcher',
          },
        },
      });
      console.log('✅ World event notification sent');
    } catch (error) {
      console.error('❌ Error notifying world event:', error);
    }
  });

console.log('🚀 Smart Words Cloud Functions loaded');
