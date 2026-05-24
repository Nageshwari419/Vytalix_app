const { ObjectId } = require('mongodb');
const collection = 'user_health_profiles';

async function insert(db, profile) {
  if (!profile) throw new Error('Missing health profile payload.');
  const result = await db.collection(collection).insertOne(profile);
  return result.insertedId;
}

async function findByUserId(db, userId) {
  if (!userId) return null;
  const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
  return db.collection(collection).findOne({ userId: _userId });
}

module.exports = {
  insert,
  findByUserId
};
