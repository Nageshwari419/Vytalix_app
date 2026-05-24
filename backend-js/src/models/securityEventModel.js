const collection = 'security_events';

async function log(db, event) {
  if (!event || !event.eventType) {
    throw new Error('Security event must include an eventType.');
  }
  return db.collection(collection).insertOne({
    ...event,
    createdAt: new Date()
  });
}

async function findRecentByUserId(db, userId, limit = 10) {
  const { ObjectId } = require('mongodb');
  const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
  return db.collection(collection)
    .find({ userId: _userId })
    .sort({ createdAt: -1 })
    .limit(limit)
    .toArray();
}

async function updateStatus(db, eventId, status) {
  const { ObjectId } = require('mongodb');
  const _id = typeof eventId === 'string' ? new ObjectId(eventId) : eventId;
  return db.collection(collection).updateOne(
    { _id },
    { $set: { status, updatedAt: new Date() } }
  );
}

module.exports = { log, findRecentByUserId, updateStatus };
