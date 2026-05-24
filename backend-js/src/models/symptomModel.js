const collection = 'menstrual_symptoms';

async function logSymptom(db, data) {
  const result = await db.collection(collection).insertOne({
    ...data,
    createdAt: new Date()
  });
  return result.insertedId;
}

module.exports = {
  logSymptom
};
