const collection = 'health_plans';

async function create(db, plan) {
  if (!plan) throw new Error('Missing health plan payload.');
  const result = await db.collection(collection).insertOne({
    ...plan,
    createdAt: plan.createdAt || new Date()
  });
  return { ...plan, _id: result.insertedId };
}

module.exports = { create };
