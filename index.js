import express from 'express';
import turnofacilApp from './backend/server.js';

const app = express();
app.use(turnofacilApp);

export default app;
