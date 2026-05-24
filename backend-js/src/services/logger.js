const preferredLevel = process.env.LOG_LEVEL || 'info';
const levels = ['debug', 'info', 'warn', 'error'];

function shouldLog(level) {
  return levels.indexOf(level) >= levels.indexOf(preferredLevel);
}

function emit(level, message, meta = {}) {
  if (!shouldLog(level)) return;
  const payload = { level, timestamp: new Date().toISOString(), message, ...meta };
  console[level === 'debug' ? 'log' : level](JSON.stringify(payload));
}

module.exports = {
  debug: (message, meta) => emit('debug', message, meta),
  info: (message, meta) => emit('info', message, meta),
  warn: (message, meta) => emit('warn', message, meta),
  error: (message, meta) => emit('error', message, meta)
};
