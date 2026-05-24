const { getDb } = require('../config/mongo');
const exerciseModel = require('../models/exerciseModel');
const logger = require('../services/logger');

async function addExercise(req, res) {
  const db = getDb();
  const data = req.body;
  if (!data || !data.user_id || !data.exercise_type) {
    return res.status(400).json({ error: 'Incomplete data.' });
  }

  try {
    const exerciseId = await exerciseModel.create(db, data);
    return res.status(201).json({
      message: 'Exercise added successfully.',
      exercise_id: exerciseId
    });
  } catch (error) {
    logger.error('Failed to add exercise', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function getExercises(req, res) {
  const db = getDb();
  const user_id = req.query.user_id || req.query.userId;
  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const results = await exerciseModel.getByUserId(db, user_id);
    return res.status(200).json(results);
  } catch (error) {
    logger.error('Failed to get exercises', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function updateExerciseStatus(req, res) {
  const db = getDb();
  const { exercise_id, completed } = req.body;
  if (!exercise_id) {
    return res.status(400).json({ error: 'Exercise ID is required.' });
  }

  try {
    const { ObjectId } = require('mongodb');
    const _id = typeof exercise_id === 'string' ? new ObjectId(exercise_id) : exercise_id;
    await db.collection('exercises').updateOne({ _id }, { $set: { completed: Boolean(completed) } });
    return res.status(200).json({ success: true, message: 'Exercise status updated.' });
  } catch (error) {
    logger.error('Failed to update exercise status', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function deleteExercise(req, res) {
  const db = getDb();
  const { exercise_id } = req.body;
  if (!exercise_id) {
    return res.status(400).json({ error: 'Exercise ID is required.' });
  }

  try {
    const { ObjectId } = require('mongodb');
    const _id = typeof exercise_id === 'string' ? new ObjectId(exercise_id) : exercise_id;
    await db.collection('exercises').deleteOne({ _id });
    return res.status(200).json({ success: true, message: 'Exercise deleted successfully.' });
  } catch (error) {
    logger.error('Failed to delete exercise', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function updateExerciseTime(req, res) {
  const db = getDb();
  const { exercise_id, exerciseTime } = req.body;
  if (!exercise_id) {
    return res.status(400).json({ error: 'Exercise ID is required.' });
  }

  try {
    const { ObjectId } = require('mongodb');
    const _id = typeof exercise_id === 'string' ? new ObjectId(exercise_id) : exercise_id;
    await db.collection('exercises').updateOne({ _id }, { $set: { exerciseTime: exerciseTime } });
    return res.status(200).json({ success: true, message: 'Exercise time updated.' });
  } catch (error) {
    logger.error('Failed to update exercise time', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  addExercise,
  getExercises,
  updateExerciseStatus,
  deleteExercise,
  updateExerciseTime
};
