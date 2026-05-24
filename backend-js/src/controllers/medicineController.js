const { getDb } = require('../config/mongo');
const medicineModel = require('../models/medicineModel');
const logger = require('../services/logger');

async function addMedicine(req, res) {
  const db = getDb();
  const data = req.body;
  logger.info('Add Medicine request received', { data });
  if (!data || !data.user_id || !data.medicine_name) {
    return res.status(400).json({ error: 'Incomplete data.' });
  }

  try {
    const medicineId = await medicineModel.create(db, data);
    return res.status(201).json({
      message: 'Medication added successfully.',
      medicine_id: medicineId
    });
  } catch (error) {
    logger.error('Failed to add medicine', { 
      error: error.message, 
      stack: error.stack,
      data_sent: data 
    });
    return res.status(500).json({ 
      error: 'Internal Server Error',
      details: error.message // Temporarily expose for debugging
    });
  }
}

async function getMedicines(req, res) {
  const db = getDb();
  const user_id = req.query.user_id || req.query.userId;
  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const results = await medicineModel.getByUserId(db, user_id);
    return res.status(200).json(results);
  } catch (error) {
    logger.error('Failed to get medicines', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function updateMedicineStatus(req, res) {
  const db = getDb();
  const { medicine_id, completed } = req.body;
  if (!medicine_id) {
    return res.status(400).json({ error: 'Medicine ID is required.' });
  }

  try {
    const { ObjectId } = require('mongodb');
    const _id = typeof medicine_id === 'string' ? new ObjectId(medicine_id) : medicine_id;
    await db.collection('medicines').updateOne({ _id }, { $set: { completed: Boolean(completed) } });
    return res.status(200).json({ success: true, message: 'Medicine status updated.' });
  } catch (error) {
    logger.error('Failed to update medicine status', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function deleteMedicine(req, res) {
  const db = getDb();
  const { medicine_id } = req.body;
  if (!medicine_id) {
    return res.status(400).json({ error: 'Medicine ID is required.' });
  }

  try {
    const { ObjectId } = require('mongodb');
    const _id = typeof medicine_id === 'string' ? new ObjectId(medicine_id) : medicine_id;
    await db.collection('medicines').deleteOne({ _id });
    return res.status(200).json({ success: true, message: 'Medicine deleted.' });
  } catch (error) {
    logger.error('Failed to delete medicine', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  addMedicine,
  getMedicines,
  updateMedicineStatus,
  deleteMedicine
};
