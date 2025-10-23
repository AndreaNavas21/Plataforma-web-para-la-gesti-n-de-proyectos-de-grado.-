<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>



<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Coordinador — Panel inicial</title>

  <!-- Bootstrap 4 -->
  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <!-- Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{
      --uts-primary:#C3D730;
      --uts-gray:#B3B3B3;
      --text-dark:#212529;
      --bg-soft:#F7F9FB;
    }
    html,body{height:100%}
    body{
      font-family:"Segoe UI", Tahoma, Geneva, Verdana, sans-serif;
      background-color:var(--bg-soft);
      color:var(--text-dark); margin:0;
    }

    /* Topbar institucional */
    .topbar{ background:#fff; border-bottom:4px solid var(--uts-primary); }
    .brand-lockup{ display:flex; align-items:center; gap:.75rem; font-weight:700; letter-spacing:.2px; }
    .brand-badge{
      width:40px; height:40px; border-radius:6px; background:var(--uts-primary);
      display:flex; align-items:center; justify-content:center; color:#23310b;
    }
    .brand-title small{ display:block; font-weight:500; color:#6c757d; letter-spacing:.3px; }

    /* Wrapper */
    .page-wrap{ min-height: calc(100vh - 56px - 56px); padding:2rem 1rem; }

    /* Panel */
    .panel{
      background:#fff; border-radius:.75rem; border:1px solid #e9ecef;
      box-shadow:0 8px 24px rgba(0,0,0,.06);
    }
    .panel-head{
      padding:1.25rem 1.25rem .75rem; border-bottom:1px solid #eef0f2;
      background-image: linear-gradient(180deg, #ffffff, #fbfcfd);
    }
    .panel-kicker{ display:inline-block; font-size:.75rem; font-weight:600; color:#596068; text-transform:uppercase; letter-spacing:.08em; margin-bottom:.25rem; }
    .panel-title{ font-size:1.35rem; font-weight:700; margin:0; }
    .panel-sub{ font-size:.95rem; color:#6b7280; margin:.25rem 0 0; }
    .panel-accent{ height:4px; width:100%; background:var(--uts-primary); }
    .panel-body{ padding:1.25rem; }

    /* Tarjetas de acceso */
    .option-card{
      height:100%; border:1px solid #e9ecef; border-radius:.75rem; overflow:hidden;
      transition: transform .08s ease, box-shadow .2s ease;
    }
    .option-card:hover{ transform: translateY(-2px); box-shadow:0 12px 24px rgba(0,0,0,.08); text-decoration:none; }
    .option-icon{
      font-size:2rem; width:56px; height:56px; border-radius:12px; display:flex; align-items:center; justify-content:center;
      background:#f5f7fa; margin-bottom:.75rem;
    }
    .btn-primary-uts{
      display:inline-flex; align-items:center; justify-content:center;
      width:100%; padding:.75rem 1rem; font-weight:700;
      background:#1f2a1c; border:none; border-radius:.5rem; color:#fff;
      transition: transform .06s ease, box-shadow .2s ease, background .2s ease;
    }
    .btn-primary-uts:hover{ transform: translateY(-1px); box-shadow:0 10px 20px rgba(0,0,0,.08); background:#27341f; color:#fff; text-decoration:none; }
    .btn-primary-uts i{ margin-right:.5rem; }

    /* Footer */
    .site-footer{ background:#fff; border-top:1px solid #e9ecef; color:#6c757d; }
    .site-footer .muted{ color:#8a8f96; }
  </style>
</head>
<body>

  <!-- Encabezado -->
  <header class="topbar">
    <div class="container d-flex align-items-center justify-content-between py-2">
      <div class="brand-lockup">
        <div class="brand-badge" aria-hidden="true"><i class="fas fa-graduation-cap"></i></div>
        <div class="brand-title">
          <span>Sistema de Proyectos</span>
          <small>Gestión y Aprobación de Proyectos de Grado</small>
        </div>
      </div>

      <div class="d-flex align-items-center">
        <span class="badge mr-3" style="background: var(--uts-gray); color:#1f2a1c; font-weight:600;">Coordinador</span>

        <!-- Botón Cerrar sesión (redirige al index y limpia user en sesión si existe) -->
        <a class="btn btn-sm btn-outline-dark" href="../index.jsp">
          <i class="fas fa-sign-out-alt" aria-hidden="true"></i> Cerrar sesión
        </a>
      </div>
    </div>
  </header>

  <!-- Contenido -->
  <main class="page-wrap">
    <div class="container">
      <section class="panel mb-4">
        <div class="panel-head">
          <span class="panel-kicker">Panel inicial</span>
          <h1 class="panel-title">
            Bienvenido
            <c:if test="${not empty user}"><c:out value="${user.nombre}"/> <c:out value="${user.apellido}"/></c:if>
          </h1>
          <p class="panel-sub">Seleccione una opción para continuar.</p>
        </div>
        <div class="panel-accent"></div>

        <div class="panel-body">
          <div class="row">
            <!-- Opción: Proyectos asignados -->
            <div class="col-md-6 mb-3">
              <a class="option-card d-block p-3 h-100" href="gestion_proyectos.jsp">
                <div class="option-icon"><i class="fas fa-clipboard-list" aria-hidden="true"></i></div>
                <h2 class="h5 font-weight-bold mb-2">Revisar proyectos asignados</h2>
                <p class="mb-3 text-muted">Consulta el listado de proyectos a tu cargo y su estado actual.</p>
                <span class="btn-primary-uts"><i class="fas fa-folder-open"></i> Entrar</span>
              </a>
            </div>

            <!-- Opción: Crear idea de proyecto -->
            <div class="col-md-6 mb-3">
              <a class="option-card d-block p-3 h-100" href="crear_idea.jsp">
                <div class="option-icon"><i class="fas fa-lightbulb" aria-hidden="true"></i></div>
                <h2 class="h5 font-weight-bold mb-2">Crear idea de proyecto</h2>
                <p class="mb-3 text-muted">Registra una nueva idea de proyecto para iniciar su evaluación.</p>
                <span class="btn-primary-uts"><i class="fas fa-plus-circle"></i> Crear</span>
              </a>
            </div>
          </div>

          <!-- Si quieres mostrar mensajes simples -->
          <c:if test="${not empty param.msg}">
            <div class="alert alert-info mt-2" role="alert">
              <i class="fas fa-info-circle mr-2"></i>
              <c:out value="${param.msg}"/>
            </div>
          </c:if>
        </div>
      </section>
    </div>
  </main>

  <!-- Pie -->
  <footer class="site-footer">
    <div class="container d-flex flex-column flex-md-row align-items-center justify-content-between py-3">
      <div class="small">
        <i class="fas fa-shield-alt mr-1" aria-hidden="true"></i>
        Sistema Seguro © 2025 — Universidad
      </div>
      <div class="small muted mt-2 mt-md-0">
        Soporte: <a href="mailto:soporte@universidad.edu">soporte@universidad.edu</a>
      </div>
    </div>
  </footer>

  <!-- JS -->
  <script src="https://code.jquery.com/jquery-3.5.1.slim.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/popper.js@1.16.1/dist/umd/popper.min.js"></script>
  <script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
</body>
</html>
