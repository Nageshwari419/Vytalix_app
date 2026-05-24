const nodemailer = require('nodemailer');
const logger = require('./logger');

let transporter;

async function getTransporter() {
  if (transporter) return transporter;

  // Check for custom SMTP credentials
  if (process.env.SMTP_HOST && process.env.SMTP_USER && process.env.SMTP_PASS) {
    logger.info('Using custom SMTP configuration for Emails.');
    transporter = nodemailer.createTransport({
      host: process.env.SMTP_HOST,
      port: process.env.SMTP_PORT || 587,
      secure: process.env.SMTP_SECURE === 'true', // true for 465, false for other ports
      auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASS,
      },
    });
  } else {
    logger.info('SMTP config missing or incomplete, falling back to Ethereal.', {
      host: !!process.env.SMTP_HOST,
      hasUser: !!process.env.SMTP_USER,
      hasPass: !!process.env.SMTP_PASS
    });
    logger.info('Creating Ethereal Test Account for Emails...');
    // Fallback: Generate ethereal.email test account
    let testAccount = await nodemailer.createTestAccount();
    transporter = nodemailer.createTransport({
      host: "smtp.ethereal.email",
      port: 587,
      secure: false,
      auth: {
        user: testAccount.user,
        pass: testAccount.pass,
      },
    });
    console.log(`\n📧 [Ethereal Email Setup] ----------------`);
    console.log(`User: ${testAccount.user}`);
    console.log(`Pass: ${testAccount.pass}`);
    console.log(`-----------------------------------------\n`);
  }
  return transporter;
}

module.exports = {
  getTransporter
};
