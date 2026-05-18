const functions = require("firebase-functions");
const nodemailer = require("nodemailer");

const gmailEmail = process.env.GMAIL_EMAIL || functions.config().gmail?.email;
const gmailPassword =
  process.env.GMAIL_PASSWORD || functions.config().gmail?.password;

const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: gmailEmail,
    pass: gmailPassword,
  },
});

exports.sendWelcomeEmail = functions.auth.user().onCreate(async (user) => {
  if (!user.email || !gmailEmail || !gmailPassword) {
    console.log("Skipping welcome email: missing email or SMTP config");
    return null;
  }

  const displayName = user.displayName || "Explorer";

  const mailOptions = {
    from: `"Taraz Discover" <${gmailEmail}>`,
    to: user.email,
    subject: "Welcome to Taraz Discover!",
    html: `
      <h2>Welcome to Taraz Discover!</h2>
      <p>Hello ${displayName},</p>
      <p>Discover the best places, events, and hidden gems in Taraz, Kazakhstan.</p>
      <p>We are glad to have you with us.</p>
    `,
  };

  await transporter.sendMail(mailOptions);
  return null;
});
