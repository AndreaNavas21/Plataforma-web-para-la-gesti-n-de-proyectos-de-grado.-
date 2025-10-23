<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Director — Proyectos pendientes</title>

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

    .btn-primary-uts{
      display:inline-flex; align-items:center; justify-content:center;
      padding:.5rem .75rem; font-weight:700;
      background:#1f2a1c; border:none; border-radius:.5rem; color:#fff;
      transition: transform .06s ease, box-shadow .2s ease, background .2s ease;
    }
    .btn-primary-uts:hover{ transform: translateY(-1px); box-shadow:0 10px 20px rgba(0,0,0,.08); background:#27341f; color:#fff; text-decoration:none; }
    .btn-primary-uts i{ margin-right:.5rem; }

    .table thead th { white-space:nowrap; }
    .muted{ color:#8a8f96; }

    /* Footer */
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
          <small>Gestión y Aprobación de Proyectos de Grado</small>
        </div>
      </div>

      <div class="d-flex align-items-center">
        <span class="badge mr-3" style="background: var(--uts-gray); color:#1f2a1c; font-weight:600;">Director</span>
        <a class="btn btn-sm btn-outline-dark" href="../index.jsp">
          <i class="fas fa-sign-out-alt" aria-hidden="true"></i> Cerrar sesión
        </a>
      </div>
    </div>
  </header>

  <!-- Resolver el ID del director (acepta id_director o id_usuario) -->
  <c:set var="directorId" value="${param.id_director}"/>
  <c:if test="${empty directorId}">
    <c:set var="directorId" value="${param.id_usuario}"/>
  </c:if>

  <!-- Contenido -->
  <main class="page-wrap">
    <div class="container">

      <section class="panel mb-4">
        <div class="panel-head">
          <span class="panel-kicker">Revisión de proyectos</span>
          <h1 class="panel-title">Pendientes de revisión (Estado 8)</h1>
          <p class="panel-sub">Solo verás los proyectos asignados a tu usuario como Director.</p>
        </div>
        <div class="panel-accent"></div>

        <div class="panel-body">
          <!-- Si no hay ID disponible, avisamos -->
          <c:if test="${empty directorId}">
            <div class="alert alert-warning">
              <i class="fas fa-exclamation-triangle mr-2"></i>
              No se pudo identificar al Director. Vuelve a ingresar desde el login.
            </div>
          </c:if>

          <!-- Consulta: SOLO proyectos del director, estado 8 -->
          <c:if test="${not empty directorId}">
            <sql:query var="rs" dataSource="${db}">
              SELECT
                p.id_proyecto,
                p.nombre_proyecto,
                p.descripcion,
                ep.nombre_estado   AS estado,
                CONCAT(u1.nombre,' ',u1.apellido) AS estudiante,
                COALESCE(CONCAT(u2.nombre,' ',u2.apellido),'—') AS coestudiante,
                CONCAT(d.nombre,' ',d.apellido)   AS director,
                p.link_proyecto
              FROM proyectos p
              INNER JOIN estado_proyecto ep ON ep.id_estado = p.estado_fk
              LEFT JOIN usuarios u1 ON u1.id_usuario = p.Estudiante1_fk
              LEFT JOIN usuarios u2 ON u2.id_usuario = p.Estudiante2_fk
              LEFT JOIN usuarios d  ON d.id_usuario  = p.Director_fk
              WHERE p.estado_fk = 8
                AND p.Director_fk = ?
              ORDER BY p.id_proyecto DESC
              <sql:param value="${directorId}"/>
            </sql:query>

            <c:if test="${empty rs.rows}">
              <div class="alert alert-info mb-0">
                <i class="fas fa-info-circle mr-2"></i>
                No hay proyectos pendientes de revisión asignados a tu usuario.
              </div>
            </c:if>

            <c:if test="${not empty rs.rows}">
              <div class="table-responsive">
                <table class="table table-sm table-hover">
                  <thead class="thead-light">
                    <tr>
                      <th>ID</th>
                      <th>Proyecto</th>
                      <th>Descripción</th>
                      <th>Estudiante</th>
                      <th>Co-estudiante</th>
                      <th>Director</th>
                      <th>Estado</th>
                      <th>Link Proyecto</th>
                      <th>Acción</th>
                    </tr>
                  </thead>
                  <tbody>
                    <c:forEach var="row" items="${rs.rows}">
                      <tr>
                        <td>${row.id_proyecto}</td>
                        <td class="font-weight-bold">${row.nombre_proyecto}</td>
                        <td class="text-muted">${row.descripcion}</td>
                        <td>${row.estudiante}</td>
                        <td>${row.coestudiante}</td>
                        <td>${row.director}</td>
                        <td><span class="badge badge-pill badge-light">${row.estado}</span></td>
                        <td>
                          <c:choose>
                            <c:when test="${not empty row.link_proyecto}">
                              <a href="${row.link_proyecto}" target="_blank" class="btn btn-sm btn-outline-secondary">
                                <i class="fas fa-external-link-alt"></i> Abrir
                              </a>
                            </c:when>
                            <c:otherwise>—</c:otherwise>
                          </c:choose>
                        </td>
                        <td>
                          <a class="btn btn-sm btn-primary-uts"
                             href="aprobar_proyecto.jsp?id_proyecto=${row.id_proyecto}&id_director=${directorId}">
                            <i class="fas fa-check-circle"></i> Revisar / Aprobar
                          </a>
                        </td>
                      </tr>
                    </c:forEach>
                  </tbody>
                </table>
              </div>
            </c:if>
          </c:if>
        </div>

        <div class="panel-accent"></div>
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

  <!-- JS Bootstrap (sin lógica propia) -->
  <script src="https://code.jquery.com/jquery-3.5.1.slim.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/popper.js@1.16.1/dist/umd/popper.min.js"></script>
  <script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
</body>
</html>
