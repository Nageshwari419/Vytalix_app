const { ObjectId } = require('mongodb');
const collection = 'medicines';

async function create(db, data) {
  let user_id = data.user_id;
  try {
    if (typeof user_id === 'string' && user_id.length === 24) {
      user_id = new ObjectId(user_id);
    }
  } catch (e) {
    logger.warn('Failed to convert user_id to ObjectId, using original value', { user_id });
  }

  const result = await db.collection(collection).insertOne({
    user_id: user_id,
    medicine_name: data.medicine_name,
    dosage: data.dosage || null,
    reminder_time: data.reminder_time || '08:00:00',
    reminder_date: data.reminder_date || new Date().toISOString().split('T')[0],
    completed: data.completed === true || data.completed === 'true' || data.completed === 1,
    createdAt: new Date()
  });
  return result.insertedId;
}

async function getByUserId(db, userId) {
  if (!userId) return [];
  const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
  return db.collection(collection).find({ user_id: _userId })
    .sort({ createdAt: -1 })
    .toArray();
}

module.exports = {
  create,
  getByUserId
};
