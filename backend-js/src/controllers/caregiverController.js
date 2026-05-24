const { getDb } = require('../config/mongo');
const caregiverModel = require('../models/caregiverModel');
const { user: userModel } = require('../models');
const logger = require('../services/logger');
const { normalizeEmail } = require('../services/utils');
const { getTransporter } = require('../services/emailService');
const nodemailer = require('nodemailer');

async function addCaregiver(req, res) {
  const db = getDb();
  const data = req.body;
  if (!data || !data.user_id || !data.email) {
    return res.status(400).json({ error: 'User ID and Email are required.' });
  }

  try {
    const email = normalizeEmail(data.email);
    const caregiverUser = await userModel.findByEmail(db, email);
    const caregiver_id = caregiverUser ? caregiverUser._id : null;

    const assignmentId = await caregiverModel.createAssignment(db, {
      caregiver_id,
      patient_id: data.user_id,
      relationship: data.relationship || 'Caregiver',
      permissions: data.permissions || [],
      caregiver_name: data.name || null,
      caregiver_email: email,
      caregiver_phone: data.phone || null,
      role: data.role || 'Family Member'
    });

    // Log activity
    const { caregiverActivity: caregiverActivityModel } = require('../models');
    await caregiverActivityModel.logActivity(db, {
      caregiver_id: caregiver_id,
      caregiver_name: data.name || caregiverUser?.fullName || 'Caregiver',
      action: `Sent invitation to patient ${data.user_id}`
    });

    // Fetch Patient Details for Email
    try {
      const patientUser = await userModel.findById(db, data.user_id);
      const patientName = patientUser ? (patientUser.fullName || patientUser.name || "A Patient") : "A Patient";

      // Send Email Notification
      const mailTransporter = await getTransporter();
      const mailOptions = {
        from: '"Vytalix Support" <support@vytalix.com>',
        to: email,
        subject: 'Vytalix - Caregiver Invitation',
        text: `You have been invited by ${patientName} to be their caregiver on Vytalix. Please log in to the Vytalix app to accept the invitation.`,
        html: `<p>You have been invited by <b>${patientName}</b> to be their caregiver on Vytalix.</p><p>Please log in to the Vytalix app or website to accept the invitation.</p>`
      };

      const info = await mailTransporter.sendMail(mailOptions);
      if (info.messageId && mailTransporter.options.host === "smtp.ethereal.email") {
        const previewUrl = nodemailer.getTestMessageUrl(info);
        logger.info('Caregiver Invitation Email Sent (Ethereal)', { email, previewUrl });
      } else {
        logger.info('Caregiver Invitation Email Sent', { email });
      }
    } catch (emailError) {
      logger.error('Failed to send caregiver invitation email', { error: emailError.message });
    }

    return res.status(201).json({ message: 'Invitation sent', assignment_id: assignmentId });
  } catch (error) {
    logger.error('Failed to add caregiver', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function getCaregivers(req, res) {
  const db = getDb();
  const user_id = req.query.user_id || req.query.userId;
  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const user = await userModel.findById(db, user_id);
    const userEmail = user ? user.email : null;

    let results = await caregiverModel.getAssignmentsByPatientId(db, user_id);
    const cgResults = await caregiverModel.getAssignmentsByCaregiver(db, user_id, userEmail);

    if (userEmail) {
      await caregiverModel.updateCaregiverIdByEmail(db, userEmail, user_id);
    }

    if (results.length === 0) {
      results = cgResults;
    } else if (cgResults.length > 0) {
      results = [...results, ...cgResults];
    }

    return res.status(200).json(results);
  } catch (error) {
    logger.error('Failed to get caregivers', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function respondInvitation(req, res) {
  const db = getDb();
  const { assignment_id, status } = req.body;
  if (!assignment_id || !status) {
    return res.status(400).json({ error: 'Assignment ID and Status are required.' });
  }

  if (!['active', 'rejected'].includes(status)) {
    return res.status(400).json({ error: "Invalid status. Must be 'active' or 'rejected'" });
  }

  try {
    const result = await caregiverModel.updateAssignmentStatus(db, assignment_id, status);
    if (result.modifiedCount > 0) {
      // Log activity
      const { caregiverActivity: caregiverActivityModel } = require('../models');
      const assignment = await db.collection('caregiver_assignments').findOne({ _id: typeof assignment_id === 'string' ? new ObjectId(assignment_id) : assignment_id });
      if (assignment) {
        await caregiverActivityModel.logActivity(db, {
          caregiver_id: assignment.caregiver_id,
          caregiver_name: assignment.caregiver_name || 'Caregiver',
          action: `${status === 'active' ? 'Accepted' : 'Rejected'} invitation from patient ${assignment.patient_id}`
        });
      }
      return res.status(200).json({ message: `Invitation status updated to ${status}` });
    } else {
      return res.status(404).json({ error: 'Assignment not found or no change made' });
    }
  } catch (error) {
    logger.error('Failed to respond to invitation', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function deleteCaregiver(req, res) {
  const db = getDb();
  const { assignment_id } = req.body;
  if (!assignment_id) {
    return res.status(400).json({ error: 'Assignment ID is required.' });
  }

  try {
    const result = await caregiverModel.deleteAssignment(db, assignment_id);
    if (result.deletedCount > 0) {
      return res.status(200).json({ message: 'Caregiver removed successfully' });
    } else {
      return res.status(404).json({ error: 'Assignment not found' });
    }
  } catch (error) {
    logger.error('Failed to delete caregiver', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  addCaregiver,
  getCaregivers,
  respondInvitation,
  deleteCaregiver
};
