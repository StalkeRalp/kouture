const functions = require('firebase-functions');
const admin = require('firebase-admin');
const nodemailer = require('nodemailer');

admin.initializeApp();

// Configuration du transporteur d'email
// ⚠️ L'utilisateur doit configurer ces variables via:
// firebase functions:config:set email.user="votre@email.com" email.pass="votre_mot_de_passe"
const gmailEmail = functions.config().email ? functions.config().email.user : '';
const gmailPassword = functions.config().email ? functions.config().email.pass : '';

const mailTransport = nodemailer.createTransport({
    service: 'gmail',
    auth: {
        user: gmailEmail,
        pass: gmailPassword,
    },
});

// 1. Envoyer un code OTP par email
exports.sendEmailOTP = functions.https.onCall(async (data, context) => {
    const email = data.email;
    if (!email) throw new functions.https.HttpsError('invalid-argument', 'Email requis.');

    // Générer un code à 6 chiffres
    const otpCode = Math.floor(100000 + Math.random() * 900000).toString();
    const expiresAt = admin.firestore.Timestamp.fromDate(new Date(Date.now() + 5 * 60 * 1000)); // 5 minutes

    try {
        // Sauvegarder dans Firestore
        await admin.firestore().collection('otps').doc(email).set({
            code: otpCode,
            expiresAt: expiresAt,
        });

        // Envoyer l'email
        const mailOptions = {
            from: `"Kouture Auth" <${gmailEmail}>`,
            to: email,
            subject: 'Votre code de vérification Kouture',
            text: `Votre code est : ${otpCode}. Il expire dans 5 minutes.`,
            html: `<b>Votre code est : ${otpCode}</b><p>Il expire dans 5 minutes.</p>`,
        };

        if (gmailEmail && gmailPassword) {
            await mailTransport.sendMail(mailOptions);
        } else {
            console.log('OTP Code (DEBUG):', otpCode);
            return { success: true, debug: true, message: 'Gmail non configuré, vérifiez les logs.' };
        }

        return { success: true };
    } catch (error) {
        console.error('Error sending OTP:', error);
        throw new functions.https.HttpsError('internal', error.message);
    }
});

// 2. Vérifier le code OTP
exports.verifyEmailOTP = functions.https.onCall(async (data, context) => {
    const { email, code } = data;
    if (!email || !code) throw new functions.https.HttpsError('invalid-argument', 'Email et code requis.');

    const doc = await admin.firestore().collection('otps').doc(email).get();
    if (!doc.exists) throw new functions.https.HttpsError('not-found', 'Aucun code trouvé.');

    const otpData = doc.data();
    const now = admin.firestore.Timestamp.now();

    if (otpData.code === code && otpData.expiresAt > now) {
        // Supprimer le code après usage
        await admin.firestore().collection('otps').doc(email).delete();
        return { success: true };
    } else {
        throw new functions.https.HttpsError('permission-denied', 'Code invalide ou expiré.');
    }
});

// 3. Réinitialiser le mot de passe avec OTP
exports.resetPasswordWithOTP = functions.https.onCall(async (data, context) => {
    const { email, code, newPassword } = data;

    // Vérification interne du code (répétée pour sécurité)
    const doc = await admin.firestore().collection('otps').doc(email).get();
    if (!doc.exists || doc.data().code !== code) {
        throw new functions.https.HttpsError('permission-denied', 'Vérification échouée.');
    }

    try {
        const user = await admin.auth().getUserByEmail(email);
        await admin.auth().updateUser(user.uid, { password: newPassword });
        await admin.firestore().collection('otps').doc(email).delete();
        return { success: true };
    } catch (error) {
        throw new functions.https.HttpsError('internal', error.message);
    }
});
