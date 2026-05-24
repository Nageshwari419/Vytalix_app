const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const authRoutes = require('./routes/auth');
const caregiverRoutes = require('./routes/caregiver');
const caregiversRoutes = require('./routes/caregivers');
const dietRoutes = require('./routes/diet');
const exercisesRoutes = require('./routes/exercises');
const healthRoutes = require('./routes/health');
const hospitalRoutes = require('./routes/hospital');
const medicinesRoutes = require('./routes/medicines');
const profileRoutes = require('./routes/profile');
const servicesRoutes = require('./routes/services');
const securityRoutes = require('./routes/security');
const notificationRoutes = require('./routes/notification');
const path = require('path');
const { errorHandler } = require('./middleware/errorHandler');

const app = express();

app.use(helmet());
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ limit: '10mb', extended: true }));
app.use(morgan('dev'));

app.use('/api/auth', authRoutes);
app.use('/api/caregiver', caregiverRoutes);
app.use('/api/caregivers', caregiversRoutes);
app.use('/api/diet', dietRoutes);
app.use('/api/exercises', exercisesRoutes);
app.use('/api/health', healthRoutes);
app.use('/api/hospital', hospitalRoutes);
app.use('/api/medicines', medicinesRoutes);
app.use('/api/profile', profileRoutes);
app.use('/api/services', servicesRoutes);
app.use('/api/security', securityRoutes);
app.use('/api/notifications', notificationRoutes);

app.use((req, res) => {
  res.status(404).json({ error: 'Endpoint not found in Node backend yet.' });
});

app.use(errorHandler);

module.exports = app;
