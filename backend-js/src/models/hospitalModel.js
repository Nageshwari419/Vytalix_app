const collection = 'hospital_visits';

async function createVisit(db, data) {
  const result = await db.collection(collection).insertOne({
    hospital_name: data.hospital_name,
    doctor_name: data.doctor_name || null,
    visit_date: data.visit_date || new Date().toISOString().split('T')[0],
    visit_time: data.visit_time || null,
    reason: data.reason || null,
    status: data.status || 'Scheduled',
    createdAt: new Date()
  });
  return result.insertedId;
}

async function getVisitsByUserId(db, userId) {
  if (!userId) return [];
  const { ObjectId } = require('mongodb');
  const _userId = typeof userId === 'string' ? new ObjectId(userId) : userId;
  return db.collection(collection).find({ user_id: _userId })
    .sort({ visit_date: -1 })
    .toArray();
}

async function deleteVisit(db, visitId) {
  const { ObjectId } = require('mongodb');
  const _id = typeof visitId === 'string' ? new ObjectId(visitId) : visitId;
  return db.collection(collection).deleteOne({ _id });
}

module.exports = {
  createVisit,
  getVisitsByUserId,
  deleteVisit
};
