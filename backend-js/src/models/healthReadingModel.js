const { ObjectId } = require('mongodb');
const collection = 'health_readings';

async function create(db, data) {
  const result = await db.collection(collection).insertOne({
    ...data,
    timestamp: new Date(),
    createdAt: new Date()
  });
  return result.insertedId;
}

async function getByUserId(db, userId, type = null) {
  if (!userId) return [];
  const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
  const query = { user_id: _userId };
  if (type) query.type = type;
  
  return db.collection(collection).find(query)
    .sort({ timestamp: -1 })
    .toArray();
}

module.exports = {
  create,
  getByUserId
};
