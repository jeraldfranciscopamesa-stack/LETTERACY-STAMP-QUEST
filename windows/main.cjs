const { app, BrowserWindow, protocol, screen, shell } = require('electron');
const fs = require('node:fs/promises');
const path = require('node:path');

protocol.registerSchemesAsPrivileged([
  {
    scheme: 'letteracy',
    privileges: {
      standard: true,
      secure: true,
      supportFetchAPI: true,
      corsEnabled: true
    }
  }
]);

const assetsRoot = path.resolve(__dirname, 'assets', 'www');
const contentTypes = {
  '.css': 'text/css; charset=utf-8',
  '.html': 'text/html; charset=utf-8',
  '.jpeg': 'image/jpeg',
  '.jpg': 'image/jpeg',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.webmanifest': 'application/manifest+json',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2'
};

function response(body, status, contentType) {
  return new Response(body, {
    status,
    headers: {
      'Content-Type': contentType,
      'X-Content-Type-Options': 'nosniff'
    }
  });
}

function registerAppProtocol() {
  protocol.handle('letteracy', async request => {
    const url = new URL(request.url);
    if (url.host !== 'app') return response('Not found', 404, 'text/plain; charset=utf-8');

    let relativePath;
    try {
      relativePath = decodeURIComponent(url.pathname).replace(/^\/+/, '') || 'index.html';
    } catch {
      return response('Bad path', 400, 'text/plain; charset=utf-8');
    }

    const filePath = path.resolve(assetsRoot, relativePath);
    if (!filePath.startsWith(assetsRoot + path.sep)) {
      return response('Not found', 404, 'text/plain; charset=utf-8');
    }

    try {
      const contents = await fs.readFile(filePath);
      return response(contents, 200, contentTypes[path.extname(filePath).toLowerCase()] || 'application/octet-stream');
    } catch (error) {
      if (error.code === 'ENOENT' || error.code === 'EISDIR') {
        return response('Not found', 404, 'text/plain; charset=utf-8');
      }
      throw error;
    }
  });
}

function createWindow() {
  const { width: screenWidth, height: screenHeight } = screen.getPrimaryDisplay().workAreaSize;
  const window = new BrowserWindow({
    width: Math.max(1000, Math.min(1680, Math.round(screenWidth * 0.92))),
    height: Math.max(650, Math.min(1020, Math.round(screenHeight * 0.9))),
    minWidth: 1000,
    minHeight: 640,
    show: false,
    autoHideMenuBar: true,
    backgroundColor: '#dff3ff',
    title: 'LETTERACY',
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
      webSecurity: true
    }
  });

  window.setMenuBarVisibility(false);
  window.webContents.on('will-navigate', (event, url) => {
    if (!url.startsWith('letteracy://app/')) event.preventDefault();
  });
  window.webContents.setWindowOpenHandler(({ url }) => {
    try {
      const target = new URL(url);
      if (target.protocol === 'https:' || target.protocol === 'mailto:') {
        shell.openExternal(url).catch(error => console.error('Could not open external link:', error));
      }
    } catch (error) {
      console.error('Could not open external link:', error);
    }
    return { action: 'deny' };
  });
  window.once('ready-to-show', () => window.show());
  window.loadURL('letteracy://app/index.html?edition=windows');
}

app.setName('LETTERACY');
app.whenReady().then(() => {
  registerAppProtocol();
  createWindow();
  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});
