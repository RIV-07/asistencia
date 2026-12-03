import { byId } from './browser.js';
import './admin.js';
import './ceremony.js';
import { setupControl } from './control.js';

function reflectVisibility() {
    document.documentElement.classList.toggle('page-hidden', document.hidden);
}
document.addEventListener('visibilitychange', reflectVisibility);
reflectVisibility();

if (byId('control')) {
    setupControl();
}
