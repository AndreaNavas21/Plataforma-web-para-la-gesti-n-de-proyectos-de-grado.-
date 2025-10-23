<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Sistema de Proyectos — Estudiante</title>

  <!-- Bootstrap 4 -->
  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <!-- Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{
      --uts-primary: #C3D730; /* acento verde */
      --uts-gray:    #B3B3B3; /* gris corporativo */
      --text-dark:   #212529;
      --bg-soft:     #F7F9FB;
    }
    html, body { height: 100%; }
    body{
      font-family: "Segoe UI", Tahoma, Geneva, Verdana, sans-serif;
      background-color: var(--bg-soft);
      color: var(--text-dark);
      margin: 0;
    }
    /* Topbar */
    .topbar{ background:#fff; border-bottom:4px solid var(--uts-primary); }
    .brand-lockup{ display:flex; align-items:center; gap:.75rem; font-weight:700; letter-spacing:.2px; }
    .brand-badge{ width:40px; height:40px; border-radius:6px; background:var(--uts-primary); display:flex; align-items:center; justify-content:center; color:#23310b; }
    .brand-title small{ display:block; font-weight:500; color:#6c757d; letter-spacing:.3px; }

    /* Layout */
    .landing-wrap{
      min-height: calc(100vh - 56px - 56px);
      display:flex; align-items:flex-start; justify-content:center;
      padding:2rem 1rem;
    }
    .panel{
      width:100%; max-width:1100px;
      background:#fff; border-radius:.75rem; border:1px solid #e9ecef;
      box-shadow:0 8px 24px rgba(0,0,0,.06); overflow:hidden;
    }
    .panel-head{
      padding:1.25rem 1.5rem; border-bottom:1px solid #eef0f2;
      background-image: linear-gradient(180deg, #ffffff, #fbfcfd);
    }
    .panel-kicker{
      display:inline-block; font-size:.75rem; font-weight:600; color:#596068;
      text-transform:uppercase; letter-spacing:.08em; margin-bottom:.25rem;
    }
    .panel-title{ font-size:1.25rem; font-weight:700; margin-bottom:.25rem; }
    .panel-sub{ font-size:.95rem; color:#6b7280; margin:0; }
    .panel-accent{ height:4px; width:100%; background:var(--uts-primary); }
    .panel-body{ padding:1.25rem; }

    /* Cards de opciones */
    .option-card{
      border:1px solid #e9ecef; border-radius:.75rem;
      padding:1.25rem; transition: box-shadow .2s ease, transform .06s ease;
      background:#fff; height:100%;
    }
    .option-card:hover{
      transform: translateY(-1px);
      box-shadow:0 10px 24px rgba(0,0,0,.06);
      text-decoration:none;
    }
    .option-icon{
      width:44px; height:44px; border-radius:.5rem; display:flex; align-items:center; justify-content:center;
      background: var(--uts-primary); color:#23310b; font-size:1.15rem; margin-right:.6rem;
    }
    .btn-primary-uts{
      display:inline-flex; align-items:center; justify-content:center;
      padding:.6rem .9rem; font-weight:700; background:#1f2a1c; border:none; border-radius:.5rem; color:#fff;
      transition: transform .06s ease, box-shadow .2s ease, background .2s ease;
    }
    .btn-primary-uts:hover{ transform: translateY(-1px); box-shadow:0 10px 20px rgba(0,0,0,.08); background:#27341f; color:#fff; text-decoration:none; }

    .site-footer{ background:#fff; border-top:1px solid #e9ecef; color:#6c757d; }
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
          <small>Rol: Estudiante</small>
        </div>
      </div>

      <!-- Cerrar sesión: vuelve al index -->
      <a class="btn btn-sm btn-outline-secondary" href="../index.jsp">
        <i class="fas fa-sign-out-alt mr-1"></i> Cerrar sesión
      </a>
    </div>
  </header>

  <c:set var="idUsuario" value="${param.id_usuario}"/>

<c:choose>
  <c:when test="${empty idUsuario}">
    <div class="container mt-3">
      <div class="alert alert-warning">
        <i class="fas fa-exclamation-triangle mr-1"></i>
        No se detectó tu identificador de usuario. Por favor ingresa desde el inicio de sesión para continuar.
        <a href="../index.jsp" class="ml-2">Volver al acceso</a>
      </div>
    </div>
  </c:when>
  <c:otherwise>
    <%-- URLs robustas con c:url para propagar id_usuario --%>
    <c:url var="urlBuscar" value="buscar_proyecto.jsp">
      <c:param name="id_usuario" value="${idUsuario}"/>
    </c:url>
    <c:url var="urlGestionar" value="gestionar_proyecto.jsp">
      <c:param name="id_usuario" value="${idUsuario}"/>
    </c:url>

    <%-- ...y en los href usa ${urlBuscar} y ${urlGestionar} --%>
    <!-- Opción 1: Buscar proyectos -->
    <div class="col-md-6 mb-3">
      <a class="option-card d-block h-100" href="${urlBuscar}">
        <!-- contenido igual -->
      </a>
    </div>

    <!-- Opción 2: Gestionar mi proyecto -->
    <div class="col-md-6 mb-3">
      <a class="option-card d-block h-100" href="${urlGestionar}">
        <!-- contenido igual -->
      </a>
    </div>
  </c:otherwise>
</c:choose>

  <!-- Contenido -->
  <main class="landing-wrap">
    <section class="panel">
      <div class="panel-head">
        <span class="panel-kicker">Inicio</span>
        <h1 class="panel-title mb-0">Bienvenido(a)</h1>
        <p class="panel-sub">Seleccione una opción para continuar.</p>
      </div>
      <div class="panel-accent"></div>

      <div class="panel-body">
        <div class="row">
          <!-- Opción 1: Buscar proyectos -->
          <div class="col-md-6 mb-3">
            <a class="option-card d-block h-100" href="buscar_proyecto.jsp?id_usuario=${param.id_usuario}">
              <div class="d-flex align-items-center mb-2">
                <div class="option-icon"><i class="fas fa-search"></i></div>
                <h2 class="h5 mb-0 font-weight-bold">Buscar proyectos</h2>
              </div>
              <p class="mb-3 text-muted">
                Consulta el listado de proyectos <strong>Disponibles</strong>, selecciona uno y registra el link del soporte de pago.
              </p>
              <span class="btn-primary-uts">
                <i class="fas fa-arrow-right mr-2"></i> Ir a buscar proyectos
              </span>
            </a>
          </div>

          <!-- Opción 2: Gestionar mi proyecto -->
          <div class="col-md-6 mb-3">
            <a class="option-card d-block h-100" href="gestionar_proyecto.jsp?id_usuario=${param.id_usuario}">
              <div class="d-flex align-items-center mb-2">
                <div class="option-icon"><i class="fas fa-tasks"></i></div>
                <h2 class="h5 mb-0 font-weight-bold">Gestionar mi proyecto</h2>
              </div>
              <p class="mb-3 text-muted">
                Consulta el estado de tu proyecto elegido y la comunicación de aprobación por Coordinación.
              </p>
              <span class="btn-primary-uts">
                <i class="fas fa-arrow-right mr-2"></i> Ir a gestionar
              </span>
            </a>
          </div>
        </div>
      </div>
    </section>
  </main>

  <!-- Pie -->
  <footer class="site-footer">
    <div class="container d-flex flex-column flex-md-row align-items-center justify-content-between py-3">
      <div class="small">
        <i class="fas fa-shield-alt mr-1" aria-hidden="true"></i>
        Sistema Seguro © 2025 — Universidad
      </div>
      <div class="small text-muted mt-2 mt-md-0">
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
