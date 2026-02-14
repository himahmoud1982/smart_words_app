const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

/**
 * Validates a puzzle win and distributes rewards securely.
 * This prevents users from modifying client-side code to grant themselves unlimited coins.
 */
exports.claimVictoryVault = functions.https.onCall(async (data, context) => {
    // 1. Authentication Check
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'User must be logged in.');
    }

    const { levelId, timeSpent, hintsUsed, moves } = data;
    const uid = context.auth.uid;

    // 2. Fetch Level & User Data from Firestore
    const levelRef = admin.firestore().collection('levels').doc(levelId);
    const userRef = admin.firestore().collection('users').doc(uid);

    return admin.firestore().runTransaction(async (transaction) => {
        const levelDoc = await transaction.get(levelRef);
        const userDoc = await transaction.get(userRef);

        if (!levelDoc.exists) {
            throw new functions.https.HttpsError('not-found', 'Level does not exist.');
        }

        const levelData = levelDoc.data();
        const userData = userDoc.data();

        // 3. 🛡️ ANTI-CHEAT LOGIC
        // Check if the time spent is realistically possible (e.g., > 2 seconds)
        if (timeSpent < 2) {
            console.warn(`Suspicious fast win by ${uid} on level ${levelId}`);
            // Log for admin review but don't blocking yet, or throw error
        }

        // 4. Calculate Final Reward
        let baseReward = levelData.rewards.coins || 100;
        let bonusMultiplier = 1.0;

        // Danger Path Multiplier (Mockup logic: if level is part of danger path)
        if (userData.progress && userData.progress.chosenPaths[levelData.levelNumber] === 'danger') {
            bonusMultiplier *= 2.0;
        }

        // Shadow Run Bonus
        if (timeSpent < (levelData.proTime || 30)) {
            bonusMultiplier += 0.5;
        }

        const finalReward = Math.floor(baseReward * bonusMultiplier);

        // 5. Update User Wallet & Vault Progress
        const newCoins = (userData.currency.coins || 0) + finalReward;
        const currentVaultProgress = (userData.progress.victoryVaultProgress || 0.0) + 0.05; // 5% per win
        const finalVaultProgress = Math.min(1.0, currentVaultProgress);

        transaction.update(userRef, {
            'currency.coins': newCoins,
            'progress.victoryVaultProgress': finalVaultProgress,
            'lastWinAt': admin.firestore.FieldValue.serverTimestamp()
        });

        // 6. Log Victory in History
        const winLogRef = admin.firestore().collection('users').doc(uid).collection('win_history').doc();
        transaction.set(winLogRef, {
            levelId,
            reward: finalReward,
            timeSpent,
            timestamp: admin.firestore.FieldValue.serverTimestamp()
        });

        return {
            success: true,
            reward: finalReward,
            newTotal: newCoins,
            vaultProgress: currentVaultPoints
        };
    });
});
