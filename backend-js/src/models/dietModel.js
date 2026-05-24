const { ObjectId } = require('mongodb');
const collection = 'diets';

async function create(db, data) {
  const result = await db.collection(collection).insertOne({
    user_id: typeof data.user_id === 'string' ? new ObjectId(data.user_id) : data.user_id,
    meal_type: data.meal_type,
    food_items: data.food_items,
    meal_time: data.meal_time || null,
    completed: data.completed === true || data.completed === 'true' || data.completed === 1,
    calories: Number(data.calories) || 0,
    protein: data.protein || 'N/A',
    date: data.date || new Date().toISOString().split('T')[0],
    createdAt: new Date()
  });
  return result.insertedId;
}

async function getByUserId(db, userId) {
  if (!userId) return [];
  const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
  return db.collection(collection).find({ user_id: _userId })
    .sort({ date: -1, meal_time: 1 })
    .toArray();
}

module.exports = {
  create,
  getByUserId
};
