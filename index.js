import express from 'expres';
import turnofacilApp from './backend/server.js';

const app = express();
app.use(turnofacilApp);

export default app;
