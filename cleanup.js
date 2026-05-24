const fs = require('fs');
const path = require('path');

const folders = ['config', 'controllers', 'routes', 'services'];
const basePath = 'd:\\E\\MobileApplication\\Project\\backend-js';
const logFile = 'd:\\E\\MobileApplication\\Project\\cleanup.log';

function log(msg) {
  console.log(msg);
}

log("Script started");

folders.forEach(folder => {
  const fullPath = path.join(basePath, folder);
  try {
    if (fs.existsSync(fullPath)) {
      log(`Deleting ${fullPath}...`);
      fs.rmSync(fullPath, { recursive: true, force: true });
      log(`Deleted ${fullPath}`);
    } else {
      log(`Folder ${fullPath} does not exist`);
    }
  } catch (err) {
    log(`Failed to delete ${fullPath}: ${err.message}`);
  }
});

log("Script finished");
