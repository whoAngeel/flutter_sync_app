// backend/server.js

const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const PORT = 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json({ limit: '50mb' }));
app.use(bodyParser.urlencoded({ limit: '50mb', extended: true }));

// Base de datos en memoria (para pruebas)
let forms = [];
let formIdCounter = 1;

// Logging middleware
app.use((req, res, next) => {
  console.log(`\n📨 ${req.method} ${req.path}`);
  console.log(`⏰ ${new Date().toISOString()}`);
  next();
});

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'Server is running' });
});

// Crear un formulario
app.post('/api/forms', (req, res) => {
  try {
    const { title, description, imageBase64, createdAt } = req.body;

    if (!title || !description) {
      return res.status(400).json({
        error: 'Título y descripción son requeridos',
      });
    }

    const form = {
      id: formIdCounter++,
      title,
      description,
      hasImage: !!imageBase64,
      imageSize: imageBase64 ? imageBase64.length : 0,
      createdAt,
      receivedAt: new Date().toISOString(),
    };

    // No guardamos la imagen en memoria para ahorrar espacio
    // En producción, guardarías esto en S3, Cloudinary, etc.

    forms.push(form);

    console.log(`✅ Formulario guardado: "${title}"`);
    console.log(`   📊 Total formularios: ${forms.length}`);
    console.log(`   📷 Tiene imagen: ${form.hasImage ? 'Sí' : 'No'}`);

    res.status(201).json({
      success: true,
      message: 'Formulario guardado exitosamente',
      data: form,
    });
  } catch (error) {
    console.error('❌ Error:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: error.message,
    });
  }
});

// Crear múltiples formularios (batch)
app.post('/api/forms/batch', (req, res) => {
  try {
    const { forms: formsData } = req.body;

    if (!Array.isArray(formsData) || formsData.length === 0) {
      return res.status(400).json({
        error: 'Se requiere un array de formularios',
      });
    }

    const savedForms = [];

    for (const formData of formsData) {
      const { title, description, imageBase64, createdAt } = formData;

      const form = {
        id: formIdCounter++,
        title,
        description,
        hasImage: !!imageBase64,
        createdAt,
        receivedAt: new Date().toISOString(),
      };

      forms.push(form);
      savedForms.push(form);
    }

    console.log(`✅ ${savedForms.length} formularios guardados en batch`);

    res.status(201).json({
      success: true,
      message: `${savedForms.length} formularios guardados`,
      data: savedForms,
    });
  } catch (error) {
    console.error('❌ Error:', error);
    res.status(500).json({
      error: 'Error interno del servidor',
      message: error.message,
    });
  }
});

// Obtener todos los formularios
app.get('/api/forms', (req, res) => {
  res.json({
    success: true,
    count: forms.length,
    data: forms,
  });
});

// Obtener un formulario por ID
app.get('/api/forms/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const form = forms.find((f) => f.id === id);

  if (!form) {
    return res.status(404).json({
      error: 'Formulario no encontrado',
    });
  }

  res.json({
    success: true,
    data: form,
  });
});

// Eliminar un formulario
app.delete('/api/forms/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const index = forms.findIndex((f) => f.id === id);

  if (index === -1) {
    return res.status(404).json({
      error: 'Formulario no encontrado',
    });
  }

  forms.splice(index, 1);
  console.log(`🗑️ Formulario ${id} eliminado`);

  res.json({
    success: true,
    message: 'Formulario eliminado',
  });
});

// Limpiar todos los formularios
app.delete('/api/forms', (req, res) => {
  const count = forms.length;
  forms = [];
  formIdCounter = 1;

  console.log(`🧹 ${count} formularios eliminados`);

  res.json({
    success: true,
    message: `${count} formularios eliminados`,
  });
});

// Iniciar servidor
app.listen(PORT, () => {
  console.log('');
  console.log('═══════════════════════════════════════════');
  console.log('🚀 Servidor iniciado');
  console.log(`📍 http://localhost:${PORT}`);
  console.log(`🏥 Health: http://localhost:${PORT}/api/health`);
  console.log('═══════════════════════════════════════════');
  console.log('');
});