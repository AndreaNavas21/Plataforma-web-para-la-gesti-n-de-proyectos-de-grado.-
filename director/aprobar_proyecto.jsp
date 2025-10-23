<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Director — Aprobar/Aplazar proyecto</title>

  <!-- Bootstrap 4 -->
  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <!-- Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{ --uts-primary:#C3D730; --uts-gray:#B3B3B3; --text-dark:#212529; --bg-soft:#F7F9FB; }
    html,body{height:100%}
    body{ font-family:"Segoe UI", Tahoma, Geneva, Verdana, sans-serif; background-color:var(--bg-soft); color:var(--text-dark); margin:0; }

    .topbar{ background:#fff; border-bottom:4px solid var(--uts-primary); }
    .brand-lockup{ display:flex; align-items:center; gap:.75rem; font-weight:700; letter-spacing:.2px; }
    .brand-badge{ width:40px; height:40px; border-radius:6px; background:var(--uts-primary); display:flex; align-items:center; justify-content:center; color:#23310b; }
    .brand-title small{ display:block; font-weight:500; color:#6c757d; letter-spacing:.3px; }

    .page-wrap{ min-height: calc(100vh - 56px - 56px); padding:2rem 1rem; }

    .panel{ background:#fff; border-radius:.75rem; border:1px solid #e9ecef; box-shadow:0 8px 24px rgba(0,0,0,.06); }
    .panel-head{ padding:1.25rem 1.25rem .75rem; border-bottom:1px solid #eef0f2; background-image: linear-gradient(180deg, #ffffff, #fbfcfd); }
    .panel-kicker{ display:inline-block; font-size:.75rem; font-weight:600; color:#596068; text-transform:uppercase; letter-spacing:.08em; margin-bottom:.25rem; }
    .panel-title{ font-size:1.35rem; font-weight:700; margin:0; }
    .panel-sub{ font-size:.95rem; color:#6b7280; margin:.25rem 0 0; }
    .panel-accent{ height:4px; width:100%; background:var(--uts-primary); }
    .panel-body{ padding:1.25rem; }

    .btn-primary-uts{ display:inline-flex; align-items:center; justify-content:center; padding:.5rem .75rem; font-weight:700; background:#1f2a1c; border:none; border-radius:.5rem; color:#fff; transition: transform .06s ease, box-shadow .2s ease, background .2s ease; }
    .btn-primary-uts:hover{ transform: translateY(-1px); box-shadow:0 10px 20px rgba(0,0,0,.08); background:#27341f; color:#fff; text-decoration:none; }
    .btn-primary-uts i{ margin-right:.5rem; }

    .muted{ color:#8a8f96; }
    .table thead th{ white-space:nowrap; }
    .alert{ border:1px solid #e9ecef; border-left:6px solid var(--uts-primary); border-radius:.5rem; }
  </style>
</head>
<body>

  <!-- Topbar -->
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
        <a class="btn btn-sm btn-outline-dark" href="../index.jsp"><i class="fas fa-sign-out-alt"></i> Cerrar sesión</a>
      </div>
    </div>
  </header>

  <!-- Resolver id del Director -->
  <c:set var="directorId" value="${param.id_director}"/>
  <c:if test="${empty directorId}">
    <c:set var="directorId" value="${param.id_usuario}"/>
  </c:if>

  <!-- Procesamiento de acciones -->
  <c:if test="${not empty directorId and not empty param.id_proyecto}">
    <c:choose>
      <c:when test="${param.accion eq 'guardar_obs' and not empty param.obs_director}">
        <sql:update var="updObs" dataSource="${db}">
          UPDATE informe_proyecto
             SET obs_director = ?
           WHERE proyecto_fk = ?
          <sql:param value="${param.obs_director}"/>
          <sql:param value="${param.id_proyecto}"/>
        </sql:update>

        <c:if test="${updObs == 0}">
          <sql:update var="insObs" dataSource="${db}">
            INSERT INTO informe_proyecto (proyecto_fk, obs_director)
                 VALUES (?, ?)
            <sql:param value="${param.id_proyecto}"/>
            <sql:param value="${param.obs_director}"/>
          </sql:update>
        </c:if>

        <c:set var="msg" value="Observaciones del director guardadas correctamente."/>
      </c:when>

      <c:when test="${param.accion eq 'aprobar'}">
        <sql:update var="updEstado" dataSource="${db}">
          UPDATE proyectos
             SET estado_fk = 5
           WHERE id_proyecto = ?
             AND Director_fk = ?
          <sql:param value="${param.id_proyecto}"/>
          <sql:param value="${directorId}"/>
        </sql:update>
        <c:set var="msg" value="Proyecto aprobado por director (Estado 5)."/>
      </c:when>

      <c:when test="${param.accion eq 'aplazar'}">
        <sql:update var="updEstado" dataSource="${db}">
          UPDATE proyectos
             SET estado_fk = 4
           WHERE id_proyecto = ?
             AND Director_fk = ?
          <sql:param value="${param.id_proyecto}"/>
          <sql:param value="${directorId}"/>
        </sql:update>
        <c:set var="msg" value="Proyecto aplazado (Estado 4)."/>
      </c:when>
    </c:choose>
  </c:if>

  <sql:query var="det" dataSource="${db}">
    SELECT
      p.id_proyecto,
      p.nombre_proyecto,
      p.descripcion,
      p.link_proyecto,
      ep.nombre_estado AS estado,
      CONCAT(e1.nombre,' ',e1.apellido) AS estudiante1,
      COALESCE(CONCAT(e2.nombre,' ',e2.apellido),'—') AS estudiante2,
      CONCAT(d.nombre,' ',d.apellido)  AS director,
      COALESCE(CONCAT(ev.nombre,' ',ev.apellido),'—') AS evaluador,
      ip.obs_estudiante,
      ip.obs_director,
      ip.obs_evaluador
    FROM proyectos p
    INNER JOIN estado_proyecto ep ON ep.id_estado = p.estado_fk
    LEFT JOIN usuarios e1 ON e1.id_usuario = p.Estudiante1_fk
    LEFT JOIN usuarios e2 ON e2.id_usuario = p.Estudiante2_fk
    LEFT JOIN usuarios d  ON d.id_usuario  = p.Director_fk
    LEFT JOIN usuarios ev ON ev.id_usuario = p.Evaluador_fk
    LEFT JOIN informe_proyecto ip ON ip.proyecto_fk = p.id_proyecto
    WHERE p.id_proyecto = ?
      AND p.Director_fk = ?
    <sql:param value="${param.id_proyecto}"/>
    <sql:param value="${directorId}"/>
  </sql:query>

  <c:set var="obsDirectorDisplay" value="${not empty det.rows ? det.rows[0].obs_director : ''}"/>
  <c:if test="${param.accion eq 'guardar_obs' and not empty param.obs_director}">
    <c:set var="obsDirectorDisplay" value="${param.obs_director}"/>
  </c:if>

  <main class="page-wrap">
    <div class="container">

      <section class="panel mb-4">
        <div class="panel-head">
          <span class="panel-kicker">Detalle de proyecto</span>
          <h1 class="panel-title">
            <c:choose>
              <c:when test="${not empty det.rows}">${det.rows[0].nombre_proyecto}</c:when>
              <c:otherwise>Proyecto no encontrado</c:otherwise>
            </c:choose>
          </h1>
          <p class="panel-sub">ID: <c:out value="${param.id_proyecto}"/></p>
        </div>
        <div class="panel-accent"></div>

        <div class="panel-body">
          <c:if test="${not empty msg}">
            <div class="alert alert-success mb-3"><i class="fas fa-check-circle mr-2"></i><c:out value="${msg}"/></div>
          </c:if>

          <c:if test="${empty det.rows}">
            <div class="alert alert-warning">
              <i class="fas fa-exclamation-triangle mr-2"></i>
              No se encontró el proyecto o no está asignado a este director.
            </div>
          </c:if>

          <c:if test="${not empty det.rows}">
            <c:set var="row" value="${det.rows[0]}"/>

            <!-- Datos principales -->
            <div class="mb-3">
              <span class="badge badge-pill badge-light">Estado: <strong>${row.estado}</strong></span>
            </div>

            <div class="row">
              <div class="col-md-6">
                <div class="card mb-3">
                  <div class="card-body">
                    <h5 class="card-title mb-2">Información del proyecto</h5>
                    <p class="mb-1"><strong>Nombre:</strong> ${row.nombre_proyecto}</p>
                    <p class="mb-1"><strong>Descripción:</strong> <span class="text-muted">${row.descripcion}</span></p>
                    <p class="mb-1"><strong>Director:</strong> ${row.director}</p>
                    <p class="mb-0"><strong>Evaluador:</strong> ${row.evaluador}</p>
                  </div>
                </div>
              </div>

              <div class="col-md-6">
                <div class="card mb-3">
                  <div class="card-body">
                    <h5 class="card-title mb-2">Estudiantes</h5>
                    <p class="mb-1"><strong>Estudiante 1:</strong> ${row.estudiante1}</p>
                    <p class="mb-0"><strong>Estudiante 2:</strong> ${row.estudiante2}</p>
                  </div>
                </div>
              </div>
            </div>

            <!-- Enlaces -->
            <div class="card mb-3">
              <div class="card-body">
                <h5 class="card-title mb-3">Enlaces</h5>
                <div class="d-flex flex-wrap">
                  <div class="mr-3 mb-2">
                    <strong>Link proyecto:</strong>
                    <c:choose>
                      <c:when test="${not empty row.link_proyecto}">
                        <a class="btn btn-sm btn-outline-secondary ml-2" target="_blank" href="${row.link_proyecto}">
                          <i class="fas fa-external-link-alt"></i> Abrir
                        </a>
                      </c:when>
                      <c:otherwise>—</c:otherwise>
                    </c:choose>
                  </div>
                </div>
              </div>
            </div>

            <!-- Observaciones -->
            <div class="card mb-3">
              <div class="card-body">
                <h5 class="card-title mb-3">Observaciones</h5>

                <div class="row">
                  <!-- Columna izquierda: estudiante, evaluador y (nuevo) director guardadas -->
                  <div class="col-md-6">
                    <div class="mb-3">
                      <label class="font-weight-bold d-block">Del estudiante</label>
                      <div class="p-2 border rounded bg-light">
                        <c:choose>
                          <c:when test="${not empty row.obs_estudiante}">
                            <pre class="mb-0" style="white-space:pre-wrap;">${row.obs_estudiante}</pre>
                          </c:when>
                          <c:otherwise><span class="text-muted">Sin observaciones.</span></c:otherwise>
                        </c:choose>
                      </div>
                    </div>

                    <div class="mb-3">
                      <label class="font-weight-bold d-block">Del evaluador</label>
                      <div class="p-2 border rounded bg-light">
                        <c:choose>
                          <c:when test="${not empty row.obs_evaluador}">
                            <pre class="mb-0" style="white-space:pre-wrap;">${row.obs_evaluador}</pre>
                          </c:when>
                          <c:otherwise><span class="text-muted">Sin observaciones.</span></c:otherwise>
                        </c:choose>
                      </div>
                    </div>

                    <!-- NUEVO: mostrar las observaciones del director guardadas debajo del evaluador -->
                    <div>
                      <label class="font-weight-bold d-block">Del director (guardadas)</label>
                      <div class="p-2 border rounded bg-light">
                        <c:choose>
                          <c:when test="${not empty obsDirectorDisplay}">
                            <pre class="mb-0" style="white-space:pre-wrap;">${obsDirectorDisplay}</pre>
                          </c:when>
                          <c:otherwise><span class="text-muted">Sin observaciones del director aún.</span></c:otherwise>
                        </c:choose>
                      </div>
                    </div>
                  </div>

                  <!-- Columna derecha: formulario para escribir/actualizar -->
                  <div class="col-md-6">
                    <form action="aprobar_proyecto.jsp" method="post" class="h-100 d-flex flex-column">
                      <input type="hidden" name="id_proyecto"  value="${param.id_proyecto}"/>
                      <input type="hidden" name="id_director"  value="${directorId}"/>
                      <input type="hidden" name="accion"       value="guardar_obs"/>

                      <label for="obs_director" class="font-weight-bold">Del director (usted)</label>
                      <textarea id="obs_director" name="obs_director" rows="6" class="form-control mb-2"
                                placeholder="Escriba aquí sus observaciones..."><c:out value="${row.obs_director}"/></textarea>

                      <button type="submit" class="btn btn-primary-uts mt-auto">
                        <i class="fas fa-save"></i> Guardar observaciones
                      </button>
                    </form>
                  </div>
                </div>
              </div>
            </div>

            <!-- Acciones del Director (se habilitan si hay texto en obsDirectorDisplay) -->
            <c:if test="${not empty obsDirectorDisplay}">
              <div class="card">
                <div class="card-body">
                  <h5 class="card-title mb-3">Acciones del Director</h5>
                  <div class="d-flex flex-wrap">
                    <form action="aprobar_proyecto.jsp" method="post" class="mr-2 mb-2">
                      <input type="hidden" name="id_proyecto" value="${param.id_proyecto}"/>
                      <input type="hidden" name="id_director" value="${directorId}"/>
                      <input type="hidden" name="accion" value="aplazar"/>
                      <button type="submit" class="btn btn-outline-danger">
                        <i class="fas fa-times-circle"></i> Aplazar (Estado 4)
                      </button>
                    </form>

                    <form action="aprobar_proyecto.jsp" method="post" class="mb-2">
                      <input type="hidden" name="id_proyecto" value="${param.id_proyecto}"/>
                      <input type="hidden" name="id_director" value="${directorId}"/>
                      <input type="hidden" name="accion" value="aprobar"/>
                      <button type="submit" class="btn btn-outline-success">
                        <i class="fas fa-check-circle"></i> Aprobar (Estado 5)
                      </button>
                    </form>

                    <a href="index_dir.jsp?id_director=${directorId}" class="btn btn-link mb-2 ml-auto">
                      <i class="fas fa-arrow-left"></i> Volver al listado
                    </a>
                  </div>
                </div>
              </div>
            </c:if>

            <c:if test="${empty obsDirectorDisplay}">
              <div class="alert alert-info mt-3">
                <i class="fas fa-info-circle mr-2"></i>
                Para habilitar las acciones, primero registre sus observaciones de director y guárdelas.
              </div>
            </c:if>
          </c:if>
        </div>

        <div class="panel-accent"></div>
        <div class="d-flex justify-content-between align-items-center p-2">
          <small class="muted">Flujo: Guardar observaciones → Aprobar o Aplazar.</small>
          <a class="btn btn-sm btn-outline-dark" href="index_dir.jsp?id_director=${directorId}">
            <i class="fas fa-home"></i> Listado del Director
          </a>
        </div>
      </section>

    </div>
  </main>

  <footer class="site-footer">
    <div class="container d-flex flex-column flex-md-row align-items-center justify-content-between py-3">
      <div class="small"><i class="fas fa-shield-alt mr-1"></i>Sistema Seguro © 2025 — Universidad</div>
      <div class="small muted mt-2 mt-md-0">Soporte: <a href="mailto:soporte@universidad.edu">soporte@universidad.edu</a></div>
    </div>
  </footer>

  <!-- JS de Bootstrap (sin JS propio) -->
  <script src="https://code.jquery.com/jquery-3.5.1.slim.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/popper.js@1.16.1/dist/umd/popper.min.js"></script>
  <script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
</body>
</html>
