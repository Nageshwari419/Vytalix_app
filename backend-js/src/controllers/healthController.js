const { getDb } = require('../config/mongo');
const healthReadingModel = require('../models/healthReadingModel');
const symptomModel = require('../models/symptomModel');
const logger = require('../services/logger');
const { ObjectId } = require('mongodb');

async function addReading(req, res) {
  const db = getDb();
  const data = req.body;
  if (!data || !data.user_id || !data.type || data.value === undefined) {
    return res.status(400).json({ error: 'Incomplete data.' });
  }

  try {
    const readingId = await healthReadingModel.create(db, data);
    return res.status(201).json({
      message: 'Reading added',
      reading_id: readingId,
      timestamp: new Date().toISOString()
    });
  } catch (error) {
    logger.error('Failed to add health reading', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function getReadings(req, res) {
  const db = getDb();
  const user_id = req.query.user_id || req.query.userId;
  const { type } = req.query;
  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const results = await healthReadingModel.getByUserId(db, user_id, type);
    return res.status(200).json(results);
  } catch (error) {
    logger.error('Failed to get health readings', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function addSymptom(req, res) {
  const db = getDb();
  const data = req.body;
  if (!data || !data.user_id || !data.symptom_type) {
    return res.status(400).json({ error: 'Incomplete data. Needs user_id and symptom_type.' });
  }

  try {
    await symptomModel.logSymptom(db, data);
    return res.status(201).json({ message: 'Symptom logged successfully.' });
  } catch (error) {
    logger.error('Failed to log symptom', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function getTodaySchedule(req, res) {
  const db = getDb();
  const user_id = req.query.user_id || req.query.userId;
  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  const _userId = typeof user_id === 'string' ? new ObjectId(user_id) : user_id;
  const todayStr = new Date().toISOString().split('T')[0];

  try {
    const [diets, exercises, medicines] = await Promise.all([
      db.collection('diets').find({ user_id: _userId, date: todayStr }).toArray(),
      db.collection('exercises').find({ user_id: _userId, date: todayStr }).toArray(),
      db.collection('medicines').find({ user_id: _userId, reminder_date: todayStr }).toArray()
    ]);

    const scheduleItems = [];

    diets.forEach(item => {
      scheduleItems.push({
        _id: item._id,
        type: 'Diet',
        title: item.meal_type || 'Diet',
        description: item.food_items || 'No items listed',
        time: item.meal_time || '00:00:00',
        completed: Boolean(item.completed),
        calories: item.calories || 0
      });
    });

    exercises.forEach(item => {
      scheduleItems.push({
        _id: item._id,
        type: 'Exercise',
        title: item.exercise_name || 'Exercise',
        description: item.description || '',
        time: item.exercise_time || '00:00:00',
        completed: Boolean(item.completed),
        duration: item.duration || 'N/A'
      });
    });

    medicines.forEach(item => {
      scheduleItems.push({
        _id: item._id,
        type: 'Medicine',
        title: item.medicine_name || 'Medication',
        description: item.dosage || 'Take as prescribed',
        time: item.reminder_time || '00:00:00',
        completed: Boolean(item.completed)
      });
    });

    scheduleItems.sort((a, b) => a.time.localeCompare(b.time));

    return res.status(200).json(scheduleItems);
  } catch (error) {
    logger.error('Failed to get today schedule', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  addReading,
  getReadings,
  addSymptom,
  getTodaySchedule
};
