const functions = require("firebase-functions");
const admin = require("firebase-admin");
const nodemailer = require("nodemailer");

admin.initializeApp();

/**
 * Callable Cloud Function — Envoie le reçu PDF par email.
 *
 * Données attendues depuis Flutter :
 *   email          : String  — adresse du destinataire
 *   name           : String  — nom complet du participant
 *   pdfBase64      : String  — PDF encodé en base64
 *   paymentRef     : String  — référence de transaction
 *   amount         : Number  — montant payé
 *   conferenceTitre: String  — nom de la conférence
 *   conferenceDate : String  — date(s) de la conférence (texte pré-formaté)
 *   conferenceLieu : String  — lieu de la conférence
 *   paymentDate    : String  — date du paiement (texte pré-formaté)
 *   paymentMode    : String  — mode de paiement
 *
 * Configuration requise (firebase functions:config:set) :
 *   email.user     : adresse Gmail expéditeur
 *   email.password : mot de passe d'application Gmail (pas le mot de passe normal)
 */
exports.sendReceiptEmail = functions.https.onCall(async (data, context) => {
  const {
    email,
    name,
    pdfBase64,
    paymentRef,
    amount,
    conferenceTitre,
    conferenceDate,
    conferenceLieu,
    paymentDate,
    paymentMode,
  } = data;

  // Validation minimale
  if (!email || !pdfBase64) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "email et pdfBase64 sont requis."
    );
  }

  // Récupérer les credentials depuis les variables d'environnement (.env)
  const emailUser = process.env.EMAIL_USER;
  const emailPass = process.env.EMAIL_PASSWORD;

  const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
      user: emailUser,
      pass: emailPass,
    },
  });

  const pdfBuffer = Buffer.from(pdfBase64, "base64");

  const htmlBody = `
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Reçu de paiement — UDM Conférence</title>
</head>
<body style="margin:0;padding:0;background:#f4f6fb;font-family:Arial,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background:#f4f6fb;padding:30px 0;">
    <tr>
      <td align="center">
        <table width="600" cellpadding="0" cellspacing="0" style="background:#ffffff;border-radius:16px;overflow:hidden;box-shadow:0 4px 24px rgba(10,38,71,0.10);">

          <!-- En-tête -->
          <tr>
            <td style="background:linear-gradient(135deg,#0A2647 0%,#144272 100%);padding:32px 40px;text-align:center;">
              <p style="margin:0;color:#D4A017;font-size:12px;letter-spacing:2px;font-weight:bold;">UNIVERSITÉ DES MASCAREIGNES</p>
              <h1 style="margin:8px 0 0;color:#ffffff;font-size:24px;font-weight:800;">UDM Conférence</h1>
              <p style="margin:8px 0 0;color:rgba(255,255,255,0.75);font-size:14px;">Système de gestion des inscriptions</p>
            </td>
          </tr>

          <!-- Badge confirmation -->
          <tr>
            <td style="padding:32px 40px 0;text-align:center;">
              <div style="display:inline-block;background:#e8f5e9;border-radius:50%;width:72px;height:72px;line-height:72px;font-size:36px;margin-bottom:16px;">✅</div>
              <h2 style="margin:0;color:#1B9C52;font-size:22px;">Paiement confirmé !</h2>
              <p style="margin:8px 0 0;color:#555;font-size:15px;">Bonjour <strong>${name}</strong>, votre inscription est validée.</p>
            </td>
          </tr>

          <!-- Montant -->
          <tr>
            <td style="padding:24px 40px 0;">
              <table width="100%" cellpadding="0" cellspacing="0" style="background:linear-gradient(135deg,#0A2647,#144272);border-radius:12px;">
                <tr>
                  <td style="padding:20px 24px;">
                    <p style="margin:0;color:rgba(255,255,255,0.75);font-size:12px;text-transform:uppercase;letter-spacing:1px;">Montant total payé</p>
                    <p style="margin:4px 0 0;color:#ffffff;font-size:32px;font-weight:900;">Rs ${amount.toFixed ? amount.toFixed(0) : amount}</p>
                  </td>
                  <td style="padding:20px 24px;text-align:right;">
                    <span style="display:inline-block;background:#1B9C52;color:#fff;font-size:12px;font-weight:bold;padding:6px 14px;border-radius:20px;">CONFIRMÉ</span>
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Détails conférence -->
          <tr>
            <td style="padding:24px 40px 0;">
              <p style="margin:0 0 12px;font-size:13px;font-weight:700;color:#0A2647;text-transform:uppercase;letter-spacing:0.5px;border-bottom:2px solid #e8edf5;padding-bottom:8px;">Détails de la conférence</p>
              <table width="100%" cellpadding="6" cellspacing="0">
                <tr>
                  <td style="color:#888;font-size:13px;width:40%;">Conférence</td>
                  <td style="color:#1a1a2e;font-size:13px;font-weight:600;">${conferenceTitre}</td>
                </tr>
                <tr style="background:#f8faff;">
                  <td style="color:#888;font-size:13px;">Date</td>
                  <td style="color:#1a1a2e;font-size:13px;font-weight:600;">${conferenceDate || "N/A"}</td>
                </tr>
                <tr>
                  <td style="color:#888;font-size:13px;">Lieu</td>
                  <td style="color:#1a1a2e;font-size:13px;font-weight:600;">${conferenceLieu || "N/A"}</td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Détails paiement -->
          <tr>
            <td style="padding:20px 40px 0;">
              <p style="margin:0 0 12px;font-size:13px;font-weight:700;color:#0A2647;text-transform:uppercase;letter-spacing:0.5px;border-bottom:2px solid #e8edf5;padding-bottom:8px;">Détails du paiement</p>
              <table width="100%" cellpadding="6" cellspacing="0">
                <tr>
                  <td style="color:#888;font-size:13px;width:40%;">Référence</td>
                  <td style="color:#1a1a2e;font-size:13px;font-weight:600;font-family:monospace;">${paymentRef}</td>
                </tr>
                <tr style="background:#f8faff;">
                  <td style="color:#888;font-size:13px;">Date du paiement</td>
                  <td style="color:#1a1a2e;font-size:13px;font-weight:600;">${paymentDate}</td>
                </tr>
                <tr>
                  <td style="color:#888;font-size:13px;">Mode de paiement</td>
                  <td style="color:#1a1a2e;font-size:13px;font-weight:600;">${paymentMode}</td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Info PDF -->
          <tr>
            <td style="padding:20px 40px 0;">
              <table width="100%" cellpadding="0" cellspacing="0" style="background:#e3f0ff;border-radius:10px;border-left:4px solid #144272;">
                <tr>
                  <td style="padding:14px 16px;">
                    <p style="margin:0;color:#144272;font-size:13px;font-weight:600;">📎 Votre reçu officiel est joint à cet email</p>
                    <p style="margin:4px 0 0;color:#555;font-size:12px;">Téléchargez le fichier PDF ci-joint et conservez-le comme preuve d'inscription.</p>
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Pied de page -->
          <tr>
            <td style="padding:32px 40px;text-align:center;border-top:1px solid #e8edf5;margin-top:24px;">
              <p style="margin:0;color:#aaa;font-size:12px;">Université des Mascareignes — UDM Conférence</p>
              <p style="margin:4px 0 0;color:#aaa;font-size:11px;">Ce message est généré automatiquement, merci de ne pas y répondre.</p>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
</body>
</html>
  `;

  await transporter.sendMail({
    from: `"UDM Conférence" <${emailUser}>`,
    to: email,
    subject: `✅ Reçu de paiement — ${conferenceTitre}`,
    html: htmlBody,
    attachments: [
      {
        filename: `recu_udm_${paymentRef}.pdf`,
        content: pdfBuffer,
        contentType: "application/pdf",
      },
    ],
  });

  return { success: true, message: "Email envoyé avec succès." };
});
