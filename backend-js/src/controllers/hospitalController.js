const { getDb } = require('../config/mongo');
const hospitalModel = require('../models/hospitalModel');
const logger = require('../services/logger');

async function addVisit(req, res) {
  const db = getDb();
  const data = req.body;
  if (!data || !data.user_id || !data.hospital_name) {
    return res.status(400).json({ error: 'Incomplete data.' });
  }

  try {
    const visitId = await hospitalModel.createVisit(db, data);
    return res.status(201).json({
      message: 'Hospital visit added successfully.',
      visit_id: visitId
    });
  } catch (error) {
    logger.error('Failed to add hospital visit', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function getVisits(req, res) {
  const db = getDb();
  const user_id = req.query.user_id || req.query.userId;
  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const results = await hospitalModel.getVisitsByUserId(db, user_id);
    return res.status(200).json(results);
  } catch (error) {
    logger.error('Failed to get hospital visits', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function deleteVisit(req, res) {
  const db = getDb();
  const { visit_id } = req.body;
  if (!visit_id) {
    return res.status(400).json({ error: 'Visit ID is required.' });
  }

  try {
    const result = await hospitalModel.deleteVisit(db, visit_id);
    if (result.deletedCount > 0) {
      return res.status(200).json({ message: 'Visit deleted successfully.' });
    } else {
      return res.status(404).json({ error: 'Visit not found.' });
    }
  } catch (error) {
    logger.error('Failed to delete hospital visit', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  addVisit,
  getVisits,
  deleteVisit
};
