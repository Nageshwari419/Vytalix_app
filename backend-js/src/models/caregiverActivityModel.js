const { ObjectId } = require('mongodb');

const collection = 'caregiver_activity';

async function logActivity(db, data) {
  const result = await db.collection(collection).insertOne({
    ...data,
    caregiver_id: data.caregiver_id ? (typeof data.caregiver_id === 'string' ? new ObjectId(data.caregiver_id) : data.caregiver_id) : null,
    timestamp: new Date(),
    createdAt: new Date()
  });
  return result.insertedId;
}

async function getActivityByCaregiver(db, caregiverId) {
  const _id = typeof caregiverId === 'string' ? new ObjectId(caregiverId) : caregiverId;
  return db.collection(collection).find({ caregiver_id: _id })
    .sort({ timestamp: -1 })
    .toArray();
}

module.exports = {
  logActivity,
  getActivityByCaregiver
};
