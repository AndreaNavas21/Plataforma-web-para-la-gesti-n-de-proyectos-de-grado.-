<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<!-- ==================== LÓGICA (sin cambios) ==================== -->
<c:if test="${not empty param.usuario and not empty param.contrasena}">
    <sql:query var="resultado" dataSource="${db}">
        SELECT u.id_usuario, u.usuario, u.nombre, u.apellido, r.id_rol, r.nombre_rol
        FROM usuarios u
        INNER JOIN roles r ON u.id_rol = r.id_rol
        WHERE u.usuario = ?
        AND u.contrasena = ?
        <sql:param value="${param.usuario}" />
        <sql:param value="${param.contrasena}" />
    </sql:query>

    <c:choose>
        <c:when test="${not empty resultado.rows}">
            <c:set var="user" value="${resultado.rows[0]}" />
            <c:choose>
                <c:when test="${user.nombre_rol eq 'ADMINISTRADOR'}">
                    <c:redirect url="/administrador/index_admin.jsp"/>
                </c:when>
                <c:when test="${user.nombre_rol eq 'COORDINACION'}">
                    <c:redirect url="/coordinacion/index_cordi.jsp"/>
                </c:when>
                <c:when test="${user.nombre_rol eq 'ESTUDIANTE'}">
                  <c:redirect url="/estudiante/index_est.jsp">
                    <c:param name="id_usuario" value="${user.id_usuario}"/>
                  </c:redirect>
                </c:when>
                <c:when test="${user.nombre_rol eq 'DIRECTOR'}">
                  <c:redirect url="/director/index_dir.jsp">
                    <c:param name="id_usuario" value="${user.id_usuario}"/>
                  </c:redirect>
                </c:when>
                <c:when test="${user.nombre_rol eq 'EVALUADOR'}">
                  <c:redirect url="/evaluador/index_eva.jsp">
                    <c:param name="id_usuario" value="${user.id_usuario}"/>
                  </c:redirect>
                </c:when>
                <c:otherwise>
                    <c:redirect url="index.jsp"/>
                </c:otherwise>
            </c:choose>
        </c:when>
        <c:otherwise>
            <c:set var="mensajeError" value="Usuario o contraseña incorrectos" scope="request" />
        </c:otherwise>
    </c:choose>
</c:if>

<c:if test="${not empty pageContext.request.method and pageContext.request.method eq 'POST'}">
    <c:if test="${empty param.usuario or empty param.contrasena}">
        <c:set var="mensajeError" value="Debe ingresar usuario y contraseña" scope="request" />
    </c:if>
</c:if>
<!-- =============================================================== -->

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Sistema de Gestión de Proyectos de Grado — Acceso</title>

  <!-- Bootstrap 4 -->
  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <!-- Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{
      /* Paleta institucional usada en las pantallas anteriores */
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

    /* Topbar institucional */
    .topbar{
      background:#fff;
      border-bottom:4px solid var(--uts-primary);
    }
    .brand-lockup{
      display:flex; align-items:center; gap:.75rem; font-weight:700; letter-spacing:.2px;
    }
    .brand-badge{
      width:40px; height:40px; border-radius:6px; background:var(--uts-primary);
      display:flex; align-items:center; justify-content:center; color:#23310b;
    }
    .brand-title small{
      display:block; font-weight:500; color:#6c757d; letter-spacing:.3px;
    }

    /* Wrapper principal */
    .landing-wrap{
      min-height: calc(100vh - 56px - 56px);
      display:flex; align-items:center; justify-content:center;
      padding:2rem 1rem;
    }

    /* Panel académico reutilizable */
    .panel{
      width:100%; max-width:760px;
      background:#fff; border-radius:.75rem; border:1px solid #e9ecef;
      box-shadow:0 8px 24px rgba(0,0,0,.06); overflow:hidden;
    }
    .panel-head{
      padding:1.5rem 1.5rem 1.25rem; border-bottom:1px solid #eef0f2;
      background-image: linear-gradient(180deg, #ffffff, #fbfcfd);
    }
    .panel-kicker{
      display:inline-block; font-size:.75rem; font-weight:600; color:#596068;
      text-transform:uppercase; letter-spacing:.08em; margin-bottom:.25rem;
    }
    .panel-title{ font-size:1.35rem; font-weight:700; margin-bottom:.25rem; }
    .panel-sub{ font-size:.95rem; color:#6b7280; margin:0; }
    .panel-accent{ height:4px; width:100%; background:var(--uts-primary); }
    .panel-body{ padding:1.5rem; }

    /* Formulario */
    .form-label{ font-weight:600; margin-bottom:.35rem; }
    .input-icon{
      position:absolute; left:.9rem; top:50%; transform:translateY(-50%);
      opacity:.9;
    }
    .form-control{
      padding-left:2.3rem;
      background:#fff; border:1px solid #e3e6ea; border-radius:.5rem;
      transition: box-shadow .2s ease, border-color .2s ease;
    }
    .form-control:focus{
      border-color:#b6c72b;
      box-shadow:0 0 0 .2rem rgba(195,215,48,.25);
    }

    .btn-primary-uts{
      display:inline-flex; align-items:center; justify-content:center;
      width:100%; padding:.85rem 1rem; font-weight:700;
      background:#1f2a1c; border:none; border-radius:.5rem; color:#fff;
      transition: transform .06s ease, box-shadow .2s ease, background .2s ease;
    }
    .btn-primary-uts:hover{
      transform: translateY(-1px);
      box-shadow:0 10px 20px rgba(0,0,0,.08);
      background:#27341f; color:#fff; text-decoration:none;
    }
    .btn-primary-uts i{ margin-right:.5rem; }

    /* Alertas */
    .alert{
      border:1px solid #e9ecef; border-left:6px solid var(--uts-primary);
      border-radius:.5rem;
    }

    /* Footer del sitio */
    .site-footer{
      background:#fff; border-top:1px solid #e9ecef; color:#6c757d;
    }
    .site-footer .muted{ color:#8a8f96; }
  </style>
</head>
<body>

  <!-- Encabezado -->
  <header class="topbar">
    <div class="container d-flex align-items-center justify-content-between py-2">
      <div class="brand-lockup">
        <div class="brand-badge" aria-hidden="true">
          <i class="fas fa-graduation-cap"></i>
        </div>
        <div class="brand-title">
          <span>Sistema de Proyectos</span>
          <small>Gestión y Aprobación de Proyectos de Grado</small>
        </div>
      </div>
      <span class="badge" style="background: var(--uts-gray); color:#1f2a1c; font-weight:600;">Acceso</span>
    </div>
  </header>

  <!-- Contenido -->
  <main class="landing-wrap">
    <section class="panel">

      <div class="panel-head">
        <span class="panel-kicker">Ingreso</span>
        <h1 class="panel-title mb-0">Iniciar sesión</h1>
        <p class="panel-sub">Use sus credenciales institucionales.</p>
      </div>
      <div class="panel-accent"></div>

      <div class="panel-body">
        <!-- Mensajes de error si aplica (se respeta tu lógica) -->
        <c:if test="${not empty mensajeError}">
          <div class="alert alert-danger mb-4" role="alert">
            <i class="fas fa-exclamation-circle mr-2" aria-hidden="true"></i>
            <c:out value="${mensajeError}" />
          </div>
        </c:if>

        <!-- Formulario (misma acción que tu código) -->
        <form action="index.jsp" method="POST" novalidate>
          <div class="form-group">
            <label for="usuario" class="form-label">Usuario</label>
            <div class="position-relative">
              <i class="fas fa-user input-icon" aria-hidden="true"></i>
              <input
                type="text"
                class="form-control"
                id="usuario"
                name="usuario"
                placeholder="Ingrese su usuario"
                value="${param.usuario}"
                required
                autofocus
                autocomplete="username" />
            </div>
          </div>

          <div class="form-group">
            <label for="contrasena" class="form-label">Contraseña</label>
            <div class="position-relative">
              <i class="fas fa-lock input-icon" aria-hidden="true"></i>
              <input
                type="password"
                class="form-control"
                id="contrasena"
                name="contrasena"
                placeholder="Ingrese su contraseña"
                required
                autocomplete="current-password" />
            </div>
          </div>

          <button type="submit" class="btn-primary-uts">
            <i class="fas fa-sign-in-alt" aria-hidden="true"></i>
            Iniciar sesión
          </button>
        </form>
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
