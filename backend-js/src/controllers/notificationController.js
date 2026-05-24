const { getDb } = require('../config/mongo');
const notificationModel = require('../models/notificationModel');
const logger = require('../services/logger');

async function getNotifications(req, res) {
  const db = getDb();
  const user_id = req.query.user_id || req.query.userId;
  const unreadOnly = req.query.unread === 'true';

  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    const results = await notificationModel.getByUserId(db, user_id, unreadOnly);
    return res.status(200).json(results);
  } catch (error) {
    logger.error('Failed to get notifications', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function markRead(req, res) {
  const db = getDb();
  const { id } = req.params;

  if (!id) {
    return res.status(400).json({ error: 'Notification ID is required.' });
  }

  try {
    const result = await notificationModel.markRead(db, id);
    if (result && result.modifiedCount > 0) {
      return res.status(200).json({ success: true, message: 'Notification marked as read.' });
    }
    return res.status(404).json({ error: 'Notification not found or already read.' });
  } catch (error) {
    logger.error('Failed to mark notification read', { error: error.message, id });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function markAllRead(req, res) {
  const db = getDb();
  const { user_id } = req.body;

  if (!user_id) {
    return res.status(400).json({ error: 'User ID is required.' });
  }

  try {
    await notificationModel.markAllRead(db, user_id);
    return res.status(200).json({ success: true, message: 'All notifications marked as read.' });
  } catch (error) {
    logger.error('Failed to mark all read', { error: error.message, user_id });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

// For testing / Triggering from other services
async function createNotification(req, res) {
  const db = getDb();
  const data = req.body;

  if (!data || !data.user_id || !data.title || !data.message) {
    return res.status(400).json({ error: 'Incomplete data.' });
  }

  try {
    const id = await notificationModel.create(db, data);
    return res.status(201).json({ success: true, message: 'Notification created.', id });
  } catch (error) {
    logger.error('Failed to create notification', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

async function seedNotifications(req, res) {
  const db = getDb();
  try {
    const users = await db.collection('users').find({}).toArray();
    if (users.length === 0) {
      return res.status(404).json({ error: 'No users found to seed notifications.' });
    }
    
    let totalInserted = 0;
    const { ObjectId } = require('mongodb');

    for (const user of users) {
      const userId = user._id;
      await db.collection('notifications').deleteMany({ user_id: userId });
      
      const notifications = [
        {
          user_id: userId,
          title: 'Snacks Reminder',
          message: 'Time for your afternoon snack: Fruit Salad.',
          type: 'diet',
          read: false,
          createdAt: new Date(Date.now() - 1000 * 60 * 10)
        },
        {
          user_id: userId,
          title: 'Exercise Reminder',
          message: 'Time for your daily 15-min walk.',
          type: 'exercise',
          read: false,
          createdAt: new Date(Date.now() - 1000 * 60 * 30)
        },
        {
          user_id: userId,
          title: 'Medication Reminder',
          message: 'Time to take your Metformin (500mg).',
          type: 'medicine',
          read: true,
          createdAt: new Date(Date.now() - 1000 * 60 * 60)
        }
      ];
      const result = await db.collection('notifications').insertMany(notifications);
      totalInserted += result.insertedCount;
    }
    return res.status(200).json({ success: true, message: `Seeded ${totalInserted} notifications across ${users.length} users.` });
  } catch (error) {
    logger.error('Failed to seed notifications', { error: error.message });
    return res.status(500).json({ error: 'Internal Server Error' });
  }
}

module.exports = {
  getNotifications,
  markRead,
  markAllRead,
  createNotification,
  seedNotifications
};
