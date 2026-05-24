const { getDb } = require('../config/mongo');
const dietModel = require('../models/dietModel');
const logger = require('../services/logger');

async function addDiet(req, res) {
  const db = getDb();
  const data = req.body;
  if (!data || !data.user_id || !data.meal_type || !data.food_items) {
    return res.status(400).json({ error: 'Incomplete data.' });
  }

  try {
    const dietId = await dietModel.create(db, data);
    return res.status(201).json({
      message: 'Diet plan added successfully.',
      diet_id: dietId
    });
  } catch (error) {
    logger.error('Failed to add diet', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function getDiets(req, res) {
  const db = getDb();
  const user_id = req.query.user_id || req.query.userId;
  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const results = await dietModel.getByUserId(db, user_id);
    return res.status(200).json(results);
  } catch (error) {
    logger.error('Failed to get diets', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function updateDietStatus(req, res) {
  const db = getDb();
  const { diet_id, completed } = req.body;
  if (!diet_id) {
    return res.status(400).json({ error: 'Diet ID is required.' });
  }

  try {
    const { ObjectId } = require('mongodb');
    const _id = typeof diet_id === 'string' ? new ObjectId(diet_id) : diet_id;
    await db.collection('diets').updateOne({ _id }, { $set: { completed: Boolean(completed) } });
    return res.status(200).json({ success: true, message: 'Diet status updated.' });
  } catch (error) {
    logger.error('Failed to update diet status', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function deleteDiet(req, res) {
  const db = getDb();
  const { diet_id } = req.body;
  if (!diet_id) {
    return res.status(400).json({ error: 'Diet ID is required.' });
  }

  try {
    const { ObjectId } = require('mongodb');
    const _id = typeof diet_id === 'string' ? new ObjectId(diet_id) : diet_id;
    await db.collection('diets').deleteOne({ _id });
    return res.status(200).json({ success: true, message: 'Diet deleted successfully.' });
  } catch (error) {
    logger.error('Failed to delete diet', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  addDiet,
  getDiets,
  updateDietStatus,
  deleteDiet
};
