const { ObjectId } = require('mongodb');
const collection = 'exercises';

async function create(db, data) {
  const result = await db.collection(collection).insertOne({
    user_id: typeof data.user_id === 'string' ? new ObjectId(data.user_id) : data.user_id,
    exercise_name: data.exercise_name || data.exercise_type,
    description: data.description || null,
    duration: data.duration || null,
    intensity: data.intensity || null,
    calories: Number(data.calories) || 0,
    video_url: data.video_url || null,
    exercise_time: data.exercise_time || null,
    date: data.date || new Date().toISOString().split('T')[0],
    completed: data.completed === true || data.completed === 'true' || data.completed === 1,
    createdAt: new Date()
  });
  return result.insertedId;
}

async function getByUserId(db, userId) {
  if (!userId) return [];
  const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
  return db.collection(collection).find({ user_id: _userId })
    .sort({ createdAt: -1, exercise_time: 1 })
    .toArray();
}

module.exports = {
  create,
  getByUserId
};
