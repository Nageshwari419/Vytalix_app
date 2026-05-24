const { ObjectId } = require('mongodb');

const collection = 'users';

function ensureObjectId(id) {
  if (!id) {
    return null;
  }
  if (ObjectId.isValid(id)) {
    return typeof id === 'string' ? new ObjectId(id) : id;
  }
  return null;
}

async function findByEmail(db, email) {
  if (!email) return null;
  return db.collection(collection).findOne({ email });
}

async function findById(db, id) {
  const _id = ensureObjectId(id);
  if (!_id) return null;
  return db.collection(collection).findOne({ _id });
}

async function create(db, user) {
  const result = await db.collection(collection).insertOne(user);
  return result.insertedId;
}

module.exports = {
  findByEmail,
  findById,
  create
};
