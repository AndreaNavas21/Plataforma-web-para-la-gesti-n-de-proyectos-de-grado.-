<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Sistema de Proyectos — Evaluador</title>

  <!-- Bootstrap 4 -->
  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <!-- Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{
      /* Paleta institucional (alineada al index.jsp) */
      --uts-primary:#C3D730;  /* acento verde UTS */
      --uts-primary-dark:#1f2a1c;
      --uts-gray:#B3B3B3;
      --bg-soft:#F7F9FB;
      --text-dark:#212529;
    }

    html, body { height: 100%; }
    body{
      background: var(--bg-soft);
      color: var(--text-dark);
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

    .page-title{ color:var(--uts-primary-dark); }
    .card-header{ background:#f7f7f7; font-weight:600; }
    .badge-estado{ background: var(--uts-primary); }

    /* Botones con acento UTS */
    .btn-outline-primary{
      border-color: var(--uts-primary);
      color: var(--uts-primary-dark);
    }
    .btn-outline-primary:hover{
      background: var(--uts-primary);
      color:#1f2a1c;
    }
    .btn-primary{
      background:#1f2a1c; border:none;
    }
    .btn-primary:hover{
      background:#24301e;
    }
  </style>
</head>
<body>

<!-- Topbar (alineada al index.jsp) -->
<header class="topbar">
  <div class="container d-flex align-items-center justify-content-between py-2">
    <div class="brand-lockup">
      <div class="brand-badge" aria-hidden="true">
        <i class="fas fa-graduation-cap"></i>
      </div>
      <div class="brand-title">
        <span>Sistema de Proyectos</span>
        <small>Panel del Evaluador</small>
      </div>
    </div>
    <a href="../index.jsp" class="btn btn-sm btn-light"><i class="fas fa-sign-out-alt"></i> Cerrar sesión</a>
  </div>
</header>

<div class="container my-4">

  <!-- Resolver id del evaluador desde parámetros -->
  <c:set var="idEvaluador" value="${empty param.id_evaluador ? param.id_usuario : param.id_evaluador}" />

  <!-- Validación suave si no llega el id del evaluador -->
  <c:if test="${empty idEvaluador}">
    <div class="alert alert-warning" role="alert">
      <i class="fas fa-exclamation-triangle"></i> Falta el parámetro <strong>id_evaluador</strong>. Agrega ?id_evaluador=ID en la URL.
    </div>
  </c:if>

  <!-- Guardar observaciones del evaluador (UPDATE; si no existe fila, INSERT) -->
  <c:if test="${param.accion == 'guardar_obs' && not empty param.id_proyecto}">
    <sql:update var="updObs" dataSource="${db}">
      UPDATE informe_proyecto
         SET obs_evaluador = NULLIF(?, '')
       WHERE proyecto_fk   = ?
      <sql:param value="${param.obs_evaluador}"/>
      <sql:param value="${param.id_proyecto}"/>
    </sql:update>

    <c:if test="${updObs == 0}">
      <sql:update var="insObs" dataSource="${db}">
        INSERT INTO informe_proyecto (proyecto_fk, obs_evaluador)
            VALUES (?, NULLIF(?, ''))
        <sql:param value="${param.id_proyecto}"/>
        <sql:param value="${param.obs_evaluador}"/>
      </sql:update>
    </c:if>

    <div class="alert alert-success mt-3" role="alert">
      <i class="fas fa-check-circle"></i> Observaciones del evaluador guardadas correctamente.
    </div>
  </c:if>

  <!-- Cambiar estado (opcional) -->
  <c:if test="${param.accion == 'cambiar_estado' && not empty param.id_proyecto && not empty param.nuevo_estado}">
    <sql:update var="updEstado" dataSource="${db}">
      UPDATE proyectos
         SET estado_fk = ?
       WHERE id_proyecto = ? AND Evaluador_fk = ?
      <sql:param value="${param.nuevo_estado}"/>
      <sql:param value="${param.id_proyecto}"/>
      <sql:param value="${idEvaluador}"/>
    </sql:update>
    <div class="alert alert-info mt-3" role="alert">
      <i class="fas fa-info-circle"></i> Estado actualizado correctamente.
    </div>
  </c:if>

  <!-- Traer nombre del evaluador para el encabezado (evita usar proyectos.rows[0]) -->
  <sql:query var="eva" dataSource="${db}">
    SELECT CONCAT(nombre,' ',apellido) AS evaluador
      FROM usuarios
     WHERE id_usuario = ?
    <sql:param value="${idEvaluador}"/>
  </sql:query>

  <!-- Consulta: proyectos asignados al evaluador en estado 5 -->
  <sql:query var="proyectos" dataSource="${db}">
    SELECT
      p.id_proyecto,
      p.nombre_proyecto,
      p.descripcion,
      p.link_proyecto,
      ep.nombre_estado AS estado,
      CONCAT(d.nombre,' ',d.apellido)  AS director,
      CONCAT(ev.nombre,' ',ev.apellido) AS evaluador,
      CONCAT(e1.nombre,' ',e1.apellido) AS estudiante1,
      CONCAT(e2.nombre,' ',e2.apellido) AS estudiante2,
      ip.obs_estudiante,
      ip.obs_director,
      ip.obs_evaluador
    FROM proyectos p
    INNER JOIN estado_proyecto ep ON ep.id_estado = p.estado_fk
    LEFT JOIN usuarios d  ON d.id_usuario  = p.Director_fk
    LEFT JOIN usuarios ev ON ev.id_usuario = p.Evaluador_fk
    LEFT JOIN usuarios e1 ON e1.id_usuario = p.Estudiante1_fk
    LEFT JOIN usuarios e2 ON e2.id_usuario = p.Estudiante2_fk
    LEFT JOIN informe_proyecto ip ON ip.proyecto_fk = p.id_proyecto
    WHERE p.estado_fk = 5
      AND p.Evaluador_fk = ?
    ORDER BY p.id_proyecto DESC
    <sql:param value="${idEvaluador}"/>
  </sql:query>

  <div class="d-flex justify-content-between align-items-center mb-3">
    <h3 class="page-title mb-0"><i class="fas fa-clipboard-check"></i> Proyectos asignados (Estado: Aprobado por Director)</h3>
    <span class="text-muted">
      Evaluador:
      <strong><c:out value="${eva.rowCount > 0 ? eva.rows[0].evaluador : ''}"/></strong>
    </span>
  </div>

  <c:choose>
    <c:when test="${proyectos.rowCount == 0}">
      <div class="alert alert-secondary" role="alert">
        <i class="fas fa-inbox"></i> No tienes proyectos asignados en estado 5.
      </div>
    </c:when>

    <c:otherwise>
      <c:forEach var="p" items="${proyectos.rows}">
        <div class="card mb-4">
          <div class="card-header d-flex justify-content-between align-items-center">
            <div>
              <span class="badge badge-estado badge-pill text-white">#<c:out value="${p.id_proyecto}"/></span>
              <span class="ml-2"><strong><c:out value="${p.nombre_proyecto}"/></strong></span>
            </div>
            <div class="text-right">
              <span class="text-muted mr-2"><i class="fas fa-tag"></i> Estado:</span>
              <span class="badge badge-success"><c:out value="${p.estado}"/></span>
            </div>
          </div>

          <div class="card-body">
            <div class="row">
              <div class="col-md-7">
                <p class="mb-2"><strong>Descripción:</strong><br/>
                  <span class="text-muted"><c:out value="${p.descripcion}"/></span>
                </p>

                <div class="mb-2">
                  <strong>Estudiante(s):</strong><br/>
                  <span><i class="fas fa-user-graduate"></i> <c:out value="${p.estudiante1}"/></span>
                  <c:if test="${not empty p.estudiante2}">
                    <span class="ml-2"><i class="fas fa-user-graduate"></i> <c:out value="${p.estudiante2}"/></span>
                  </c:if>
                </div>

                <p class="mb-2"><strong>Director:</strong> <c:out value="${p.director}"/></p>
                <p class="mb-2"><strong>Evaluador:</strong> <c:out value="${p.evaluador}"/></p>

                <div class="mb-2">
                  <strong>Links:</strong><br/>
                  <c:choose>
                    <c:when test="${not empty p.link_proyecto}">
                      <a class="btn btn-sm btn-outline-primary mr-2" href="${p.link_proyecto}" target="_blank" rel="noopener">
                        <i class="fas fa-external-link-alt"></i> Ver Proyecto
                      </a>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-secondary">Sin link del proyecto</span>
                    </c:otherwise>
                  </c:choose>
                </div>

                <hr/>

                <p class="mb-1"><strong>Observaciones del estudiante:</strong></p>
                <div class="border rounded p-2 mb-2 bg-light">
                  <c:out value="${p.obs_estudiante}" default="—"/>
                </div>

                <p class="mb-1"><strong>Observaciones del director:</strong></p>
                <div class="border rounded p-2 mb-2 bg-light">
                  <c:out value="${p.obs_director}" default="—"/>
                </div>

                <!-- Observaciones del evaluador (guardadas) debajo del director -->
                <p class="mb-1"><strong>Observaciones del evaluador (guardadas):</strong></p>
                <div class="border rounded p-2 mb-3 bg-light">
                  <c:out value="${p.obs_evaluador}" default="—"/>
                </div>
              </div>

              <div class="col-md-5">
                <!-- Form para escribir/actualizar observaciones del evaluador -->
                <form method="post" action="aprobar.jsp" class="border rounded p-3">
                  <h6 class="mb-3"><i class="fas fa-comment-dots"></i> Escribir/actualizar observaciones</h6>
                  <div class="form-group">
                    <textarea class="form-control" name="obs_evaluador" rows="4"
                              placeholder="Escribe tus observaciones..."><c:out value="${p.obs_evaluador}"/></textarea>
                  </div>
                  <input type="hidden" name="id_proyecto" value="${p.id_proyecto}"/>
                  <input type="hidden" name="id_evaluador" value="${idEvaluador}"/>
                  <input type="hidden" name="accion" value="guardar_obs"/>
                  <button type="submit" class="btn btn-success">
                    <i class="fas fa-save"></i> Guardar observaciones
                  </button>
                </form>

                <!-- Cambio de estado (ajusta los IDs si tu catálogo difiere) -->
                <form method="post" action="aprobar.jsp" class="border rounded p-3 mt-3">
                  <h6 class="mb-3"><i class="fas fa-flag-checkered"></i> Actualizar estado</h6>
                  <div class="form-group">
                    <label>Nuevo estado</label>
                    <select class="form-control" name="nuevo_estado">
                      <option value="6">6 — Aprobado por Evaluador</option>
                      <option value="4">4 — Proyecto Aplazado</option>
                    </select>
                  </div>
                  <input type="hidden" name="id_proyecto" value="${p.id_proyecto}"/>
                  <input type="hidden" name="id_evaluador" value="${idEvaluador}"/>
                  <input type="hidden" name="accion" value="cambiar_estado"/>
                  <button type="submit" class="btn btn-primary">
                    <i class="fas fa-sync-alt"></i> Cambiar estado
                  </button>
                </form>
              </div>
            </div>
          </div>
        </div>
      </c:forEach>
    </c:otherwise>
  </c:choose>
</div>

</body>
</html>
