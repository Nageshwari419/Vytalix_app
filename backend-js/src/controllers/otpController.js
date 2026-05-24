const nodemailer = require('nodemailer');
const { getDb } = require('../config/mongo');
const logger = require('../services/logger');
const twilio = require('twilio');
const { getTransporter } = require('../services/emailService');

async function sendOTP(req, res) {
  const { email } = req.body;
  if (!email) {
    return res.status(400).json({ error: 'Email is required.' });
  }

  try {
    const db = getDb();
    await db.collection('otps').createIndex({ "createdAt": 1 }, { expireAfterSeconds: 300 });

    const otp = Math.floor(1000 + Math.random() * 9000).toString();

    await db.collection('otps').deleteMany({ email: email.toLowerCase() });
    await db.collection('otps').insertOne({
      email: email.toLowerCase(),
      otp: otp,
      createdAt: new Date()
    });

    // Send Email
    const mailTransporter = await getTransporter();
    const mailOptions = {
      from: '"Vytalix Support" <support@vytalix.com>',
      to: email,
      subject: 'Vytalix - Email Verification OTP',
      text: `Your Verification Code is: ${otp}. It expires in 5 minutes.`,
      html: `<b>Your Verification Code is: <h2>${otp}</h2></b><p>It expires in 5 minutes.</p>`
    };

    const info = await mailTransporter.sendMail(mailOptions);
    
    // If using Ethereal, log preview URL
    if (info.messageId && mailTransporter.options.host === "smtp.ethereal.email") {
      const previewUrl = nodemailer.getTestMessageUrl(info);
      console.log(`\n🔑 [OTP Verification] -------------------`);
      console.log(`📧 Email: ${email}`);
      console.log(`🔢 Code:  ${otp}`);
      console.log(`🔗 Preview URL: ${previewUrl}`);
      console.log(`-----------------------------------------\n`);
      return res.status(200).json({ 
        message: 'OTP sent! View on link for dev mode.', 
        previewUrl: previewUrl 
      });
    }

    return res.status(200).json({ message: 'OTP sent successfully to your email' });
  } catch (error) {
    logger.error('Failed to send OTP', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error: ' + error.message });
  }
}

async function verifyOTP(req, res) {
  const { email, otp } = req.body;
  if (!email || !otp) {
    return res.status(400).json({ error: 'Email and OTP are required.' });
  }

  try {
    const db = getDb();
    const record = await db.collection('otps').findOne({
      email: email.toLowerCase(),
      otp: otp.toString()
    });

    if (!record) {
      return res.status(400).json({ error: 'Invalid or expired OTP.' });
    }

    await db.collection('otps').deleteOne({ _id: record._id });

    // Mark email as verified if user exists
    const result = await db.collection('users').updateOne(
      { email: { $regex: new RegExp("^" + email.toLowerCase() + "$", "i") } },
      { $set: { emailVerified: true } }
    );
    logger.info('OTP Verify: User doc update', { email, matched: result.matchedCount, modified: result.modifiedCount });

    return res.status(200).json({ message: 'OTP verified successfully.' });
  } catch (error) {
    logger.error('Failed to verify OTP', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function sendPhoneOTP(req, res) {
  const { phone } = req.body;
  if (!phone) {
    return res.status(400).json({ error: 'Phone number is required.' });
  }

  try {
    const db = getDb();
    // Use the same OTP collection, but indexed by phone
    await db.collection('otps').createIndex({ "createdAt": 1 }, { expireAfterSeconds: 300 });

    const otp = Math.floor(1000 + Math.random() * 9000).toString();

    await db.collection('otps').deleteMany({ phone: phone });
    await db.collection('otps').insertOne({
      phone: phone,
      otp: otp,
      createdAt: new Date()
    });

    // Simulate SMS Sending in console for dev logs
    console.log(`\n📱 [Phone OTP Verification] -------------------`);
    console.log(`📞 Phone: ${phone}`);
    console.log(`🔢 Code:  ${otp}`);
    console.log(`---------------------------------------------\n`);

    // Actual Twilio SMS Integration
    if (process.env.TWILIO_ACCOUNT_SID && process.env.TWILIO_AUTH_TOKEN) {
      try {
        const client = twilio(process.env.TWILIO_ACCOUNT_SID, process.env.TWILIO_AUTH_TOKEN);
        await client.messages.create({
          body: `Your Vytalix verification code is: ${otp}. It expires in 5 minutes.`,
          from: process.env.TWILIO_PHONE_NUMBER,
          to: phone
        });
        logger.info('Twilio SMS sent successfully', { phone });
      } catch (smsError) {
        logger.error('Twilio SMS failed to send', { error: smsError.message });
      }
    }

    return res.status(200).json({ message: 'Phone OTP sent successfully.' });
  } catch (error) {
    logger.error('Failed to send Phone OTP', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error: ' + error.message });
  }
}

async function verifyPhoneOTP(req, res) {
  const { phone, otp } = req.body;
  if (!phone || !otp) {
    return res.status(400).json({ error: 'Phone and OTP are required.' });
  }

  try {
    const db = getDb();
    const record = await db.collection('otps').findOne({
      phone: phone,
      otp: otp.toString()
    });

    if (!record) {
      return res.status(400).json({ error: 'Invalid or expired OTP.' });
    }

    await db.collection('otps').deleteOne({ _id: record._id });

    // Mark phone as verified if user exists
    const result = await db.collection('users').updateOne(
      { phone: phone },
      { $set: { phoneVerified: true } }
    );
    logger.info('Phone OTP Verify: User doc update', { phone, matched: result.matchedCount, modified: result.modifiedCount });

    return res.status(200).json({ message: 'Phone OTP verified successfully.' });
  } catch (error) {
    logger.error('Failed to verify Phone OTP', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  sendOTP,
  verifyOTP,
  sendPhoneOTP,
  verifyPhoneOTP
};
