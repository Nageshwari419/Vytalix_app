const { ObjectId } = require('mongodb');

const collection = 'caregiver_assignments';

async function createAssignment(db, data) {
  const result = await db.collection(collection).insertOne({
    ...data,
    status: data.status || 'pending',
    createdAt: new Date()
  });
  return result.insertedId;
}

async function getAssignmentsByPatientId(db, patientId) {
  return db.collection(collection).aggregate([
    { $match: { patient_id: patientId } },
    {
      $addFields: {
        caregiver_obj_id: {
          $cond: {
            if: { $and: [{ $ne: ["$caregiver_id", null] }, { $eq: [{ $type: "$caregiver_id" }, "string"] }] },
            then: { $toObjectId: "$caregiver_id" },
            else: "$caregiver_id"
          }
        }
      }
    },
    {
      $lookup: {
        from: 'users',
        localField: 'caregiver_obj_id',
        foreignField: '_id',
        as: 'caregiver_user'
      }
    },
    { $unwind: { path: '$caregiver_user', preserveNullAndEmptyArrays: true } }
  ]).toArray();
}

async function getAssignmentsByCaregiver(db, caregiverId, email) {
  const caregiverIdObj = ObjectId.isValid(caregiverId) ? new ObjectId(caregiverId) : caregiverId;
  const query = {
    $or: [
      { caregiver_id: caregiverIdObj },
      { caregiver_email: email, caregiver_id: null }
    ]
  };
  return db.collection(collection).aggregate([
    { $match: query },
    {
      $addFields: {
        patient_obj_id: {
          $cond: {
            if: { $and: [{ $ne: ["$patient_id", null] }, { $eq: [{ $type: "$patient_id" }, "string"] }] },
            then: { $toObjectId: "$patient_id" },
            else: "$patient_id"
          }
        }
      }
    },
    {
      $lookup: {
        from: 'users',
        localField: 'patient_obj_id',
        foreignField: '_id',
        as: 'patient_user'
      }
    },
    { $unwind: { path: '$patient_user', preserveNullAndEmptyArrays: true } }
  ]).toArray();
}

async function updateCaregiverIdByEmail(db, email, caregiverId) {
  return db.collection(collection).updateMany(
    { caregiver_email: email, caregiver_id: null },
    { $set: { caregiver_id: caregiverId } }
  );
}

async function updateAssignmentStatus(db, assignmentId, status) {
  const _id = typeof assignmentId === 'string' ? new ObjectId(assignmentId) : assignmentId;
  return db.collection(collection).updateOne(
    { _id },
    { $set: { status, updatedAt: new Date() } }
  );
}
async function updatePermissions(db, assignmentId, permissions) {
  const _id = typeof assignmentId === 'string' ? new ObjectId(assignmentId) : assignmentId;
  return db.collection(collection).updateOne(
    { _id },
    { $set: { permissions, updatedAt: new Date() } }
  );
}

async function deleteAssignment(db, assignmentId) {
  const _id = typeof assignmentId === 'string' ? new ObjectId(assignmentId) : assignmentId;
  return db.collection(collection).deleteOne({ _id });
}

module.exports = {
  createAssignment,
  getAssignmentsByPatientId,
  getAssignmentsByCaregiver,
  updateCaregiverIdByEmail,
  updateAssignmentStatus,
  updatePermissions,
  deleteAssignment
};
