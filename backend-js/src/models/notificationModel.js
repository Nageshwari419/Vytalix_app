const { ObjectId } = require('mongodb');
const collection = 'notifications';

async function create(db, data) {
  let user_id = data.user_id;
  try {
    if (typeof user_id === 'string' && user_id.length === 24) {
      user_id = new ObjectId(user_id);
    }
  } catch (e) {
    // ignore
  }

  const result = await db.collection(collection).insertOne({
    user_id: user_id,
    title: data.title,
    message: data.message,
    type: data.type || 'general', // general, medicine, diet, caregiver
    read: data.read === true || data.read === 'true',
    createdAt: data.createdAt ? new Date(data.createdAt) : new Date()
  });
  return result.insertedId;
}

async function getByUserId(db, userId, onlyUnread = false) {
  if (!userId) return [];
  const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
  
  const query = { user_id: _userId };
  if (onlyUnread) {
    query.read = false;
  }

  return db.collection(collection).find(query)
    .sort({ createdAt: -1 })
    .toArray();
}

async function markRead(db, notificationId) {
  if (!notificationId) return null;
  const _id = typeof notificationId === 'string' ? new ObjectId(notificationId) : notificationId;
  
  return db.collection(collection).updateOne(
    { _id: _id },
    { $set: { read: true } }
  );
}

async function markAllRead(db, userId) {
  if (!userId) return null;
  const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
  
  return db.collection(collection).updateMany(
    { user_id: _userId, read: false },
    { $set: { read: true } }
  );
}

module.exports = {
  create,
  getByUserId,
  markRead,
  markAllRead
};
