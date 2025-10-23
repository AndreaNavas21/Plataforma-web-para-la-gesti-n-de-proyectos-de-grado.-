<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Gestionar proyecto — Estudiante</title>

  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{ --uts-primary:#C3D730; --uts-gray:#B3B3B3; --text-dark:#212529; --bg-soft:#F7F9FB; }
    body{ background:var(--bg-soft); color:var(--text-dark); }
    .topbar{ background:#fff; border-bottom:4px solid var(--uts-primary); }
    .brand-lockup{ display:flex; align-items:center; gap:.75rem; font-weight:700; }
    .brand-badge{ width:40px;height:40px;border-radius:6px;background:var(--uts-primary);display:flex;align-items:center;justify-content:center;color:#23310b; }
    .panel{ background:#fff; border:1px solid #e9ecef; border-radius:.75rem; box-shadow:0 8px 24px rgba(0,0,0,.06); }
    .panel-head{ padding:1.25rem 1.5rem; border-bottom:1px solid #eef0f2; background-image: linear-gradient(180deg,#fff,#fbfcfd); }
    .panel-accent{ height:4px; background:var(--uts-primary); }
    .panel-body{ padding:1.25rem; }
    .btn-primary-uts{ background:#1f2a1c; color:#fff; font-weight:700; border:none; border-radius:.5rem; padding:.5rem .9rem; }
    .btn-primary-uts:hover{ background:#27341f; color:#fff; }
    .badge-state{ font-size:.85rem; }
    .muted{ color:#6c757d; }
    .item{ margin-bottom:.35rem; }
    .label{ display:inline-block; min-width:140px; color:#6c757d; }

        /* Hero de éxito */
    .hero-success{
      position: relative;
      background: linear-gradient(140deg, #e9f9ee, #d8f3e3);
      border:1px solid #d2edd9;
      border-radius:.75rem;
      box-shadow:0 8px 24px rgba(0,0,0,.06);
      overflow:hidden;
    }
    .hero-success::before{
      /* acento lateral */
      content:"";
      position:absolute; left:0; top:0; bottom:0; width:6px;
      background:#28a745;
    }
    .hero-body{ padding:1.25rem 1.25rem 1.25rem 1.5rem; }
    .hero-kicker{
      display:inline-block; font-size:.75rem; font-weight:700; letter-spacing:.05em;
      text-transform:uppercase; color:#1e7e34; margin-bottom:.25rem;
    }
    .hero-title{ margin:0; font-weight:800; color:#155724; }
    .hero-sub{ margin:.25rem 0 0 0; color:#276a3d; }
    .hero-icon{
      width:48px; height:48px; border-radius:10px;
      display:flex; align-items:center; justify-content:center;
      background:#28a745; color:#fff; font-size:1.25rem;
      margin-right:.75rem;
      box-shadow:0 6px 16px rgba(40,167,69,.25);
    }
  </style>
</head>
<body>

<header class="topbar">
  <div class="container d-flex align-items-center justify-content-between py-2">
    <div class="brand-lockup">
      <div class="brand-badge"><i class="fas fa-graduation-cap"></i></div>
      <div>
        <div>Sistema de Proyectos</div>
        <small class="text-muted">Rol: Estudiante</small>
      </div>
    </div>
    <a class="btn btn-sm btn-outline-secondary" href="../index.jsp">
      <i class="fas fa-sign-out-alt mr-1"></i> Cerrar sesión
    </a>
    <a class="btn btn-sm btn-outline-secondary" href="index_est.jsp?id_usuario=${idEst}">
                <i class="fas fa-arrow-left mr-1"></i> Volver 
    </a>
  </div>
</header>

<main class="container my-4">
  <section class="panel">
    <div class="panel-head">
      <h1 class="h4 mb-0">Gestionar mi proyecto</h1>
      <small class="text-muted">Consulta el estado y, cuando aplique, agrega tu link de proyecto y observaciones.</small>
    </div>
    <div class="panel-accent"></div>
    <div class="panel-body">

      <!-- Parámetros -->
      <c:set var="idEst" value="${param.id_usuario}" />
      <c:set var="accion" value="${param.accion}" />
      <c:set var="obsEst" value="${param.obs_estudiante}" />
      <c:set var="linkProyecto" value="${param.link_proyecto}" />

      <c:if test="${empty idEst}">
        <div class="alert alert-warning">
          <i class="fas fa-exclamation-triangle mr-1"></i>
          No se recibió el identificador del estudiante. Vuelve a <a href="index_est.jsp">Inicio Estudiante</a>.
        </div>
      </c:if>

      <c:if test="${not empty idEst}">
        <!-- Carga del proyecto del estudiante (estados 3..8) -->
        <sql:query var="qProyecto" dataSource="${db}">
          SELECT 
            p.id_proyecto, p.nombre_proyecto, p.descripcion, p.estado_fk,
            p.link_proyecto,
            e.nombre_estado,

            u1.id_usuario AS est1_id,
            IFNULL(CONCAT_WS(' ', u1.nombre, u1.apellido), '—') AS est1_nombre,

            u2.id_usuario AS est2_id,
            IFNULL(CONCAT_WS(' ', u2.nombre, u2.apellido), '—') AS est2_nombre,

            ud.id_usuario AS dir_id,
            IFNULL(CONCAT_WS(' ', ud.nombre, ud.apellido), '—') AS dir_nombre,

            ue.id_usuario AS eva_id,
            IFNULL(CONCAT_WS(' ', ue.nombre, ue.apellido), '—') AS eva_nombre
          FROM proyectos p
          LEFT JOIN usuarios u1 ON p.Estudiante1_fk = u1.id_usuario
          LEFT JOIN usuarios u2 ON p.Estudiante2_fk = u2.id_usuario
          LEFT JOIN usuarios ud ON p.Director_fk    = ud.id_usuario
          LEFT JOIN usuarios ue ON p.Evaluador_fk   = ue.id_usuario
          LEFT JOIN estado_proyecto e ON e.id_estado = p.estado_fk
          WHERE (p.Estudiante1_fk = ? OR p.Estudiante2_fk = ?)
            AND p.estado_fk IN (3,4,5,6,7,8)
          ORDER BY p.id_proyecto DESC
          LIMIT 1
          <sql:param value="${idEst}" />
          <sql:param value="${idEst}" />
        </sql:query>

        <c:choose>
          <c:when test="${qProyecto.rowCount == 0}">
            <div class="alert alert-info">
              <i class="fas fa-info-circle mr-1"></i>
              No se encontró un proyecto en estados 3 a 8 asociado a tu usuario.
            </div>
          </c:when>

          <c:otherwise>
            <c:set var="row" value="${qProyecto.rows[0]}"/>

            <!-- Tarjeta de felicitación cuando el proyecto está aprobado por evaluador o totalmente aprobado -->
            <c:if test="${row.estado_fk == 6 || row.estado_fk == 7}">
              <div class="hero-success mb-3">
                <div class="hero-body d-flex align-items-start">
                  <div class="hero-icon mr-3"><i class="fas fa-check"></i></div>
                  <div>
                    <span class="hero-kicker">Estado actual</span>
                    <h3 class="hero-title">¡Felicitaciones! 🎉</h3>
                    <p class="hero-sub mb-0">
                      Su proyecto ha sido <strong>aprobado satisfactoriamente</strong>.
                      <br/>
                      <small class="text-muted">Proyecto: <strong><c:out value="${row.nombre_proyecto}"/></strong> — Estado: <strong><c:out value="${row.nombre_estado}"/></strong></small>
                    </p>
                  </div>
                </div>
              </div>
            </c:if>

            <!-- Informe (crear si no existe) -->
            <sql:query var="qInforme" dataSource="${db}">
              SELECT id_informe, proyecto_fk, obs_estudiante, obs_director, obs_evaluador
              FROM informe_proyecto
              WHERE proyecto_fk = ?
              <sql:param value="${row.id_proyecto}" />
            </sql:query>
            <c:if test="${qInforme.rowCount == 0}">
              <sql:update var="insInforme" dataSource="${db}">
                INSERT INTO informe_proyecto (proyecto_fk, obs_estudiante, obs_director, obs_evaluador)
                VALUES (?, NULL, NULL, NULL)
                <sql:param value="${row.id_proyecto}" />
              </sql:update>
              <sql:query var="qInforme" dataSource="${db}">
                SELECT id_informe, proyecto_fk, obs_estudiante, obs_director, obs_evaluador
                FROM informe_proyecto
                WHERE proyecto_fk = ?
                <sql:param value="${row.id_proyecto}" />
              </sql:query>
            </c:if>
            <c:set var="inf" value="${qInforme.rows[0]}"/>

            <!-- Permisos (3 o 4) -->
            <c:set var="puedeGestionar" value="${row.estado_fk == 3 || row.estado_fk == 4}" />
            <c:set var="modoEdicion" value="${accion == 'gestionar' && puedeGestionar}" />

            <!-- GUARDAR: PRG (Post/Redirect/Get) -->
            <c:if test="${accion == 'guardar' && puedeGestionar}">
              <c:choose>
                <c:when test="${empty linkProyecto and empty obsEst}">
                  <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle mr-1"></i>
                    No hay cambios para guardar. Ingresa al menos el link del proyecto o una observación.
                  </div>
                </c:when>
                <c:otherwise>
                  <!-- 1) Actualizar link_proyecto si llegó -->
                  <c:if test="${not empty linkProyecto}">
                    <sql:update var="updLink" dataSource="${db}">
                      UPDATE proyectos
                      SET link_proyecto = ?
                      WHERE id_proyecto = ?
                      <sql:param value="${linkProyecto}" />
                      <sql:param value="${row.id_proyecto}" />
                    </sql:update>
                  </c:if>

                  <!-- 2) Actualizar obs_estudiante -->
                  <sql:update var="updInf" dataSource="${db}">
                    UPDATE informe_proyecto
                    SET obs_estudiante = ?
                    WHERE id_informe = ?
                    <sql:param value="${empty obsEst ? inf.obs_estudiante : obsEst}" />
                    <sql:param value="${inf.id_informe}" />
                  </sql:update>

                  <!-- 3) Cambiar a estado 8 si estaba en 3/4 -->
                  <sql:update var="updEstado" dataSource="${db}">
                    UPDATE proyectos
                    SET estado_fk = 8
                    WHERE id_proyecto = ?
                      AND estado_fk IN (3,4)
                    <sql:param value="${row.id_proyecto}" />
                  </sql:update>

                  <!-- 4) Redirect (GET limpio) para ver los cambios reflejados -->
                  <c:redirect url="gestionar_proyecto.jsp">
                    <c:param name="id_usuario" value="${idEst}" />
                    <c:param name="ok" value="1" />
                  </c:redirect>
                </c:otherwise>
              </c:choose>
            </c:if>

            <!-- Aviso de éxito si venimos del redirect -->
            <c:if test="${param.ok == '1'}">
              <div class="alert alert-success">
                <i class="fas fa-check-circle mr-1"></i>
                Cambios guardados. <strong>Pendiente revisión</strong>.
              </div>
            </c:if>

            <!-- Resumen -->
            <div class="card mb-3">
              <div class="card-body">
                <div class="d-flex justify-content-between align-items-center mb-2">
                  <h5 class="mb-0"><c:out value="${row.nombre_proyecto}"/></h5>
                  <span class="badge badge-state badge-info"><c:out value="${row.nombre_estado}"/></span>
                </div>
                <div class="muted mb-2"><c:out value="${row.descripcion}"/></div>

                <div class="row">
                  <div class="col-md-6">
                    <div class="item"><span class="label">ID Proyecto:</span> <strong>${row.id_proyecto}</strong></div>
                    <div class="item"><span class="label">Estudiante 1:</span> <c:out value="${row.est1_nombre}"/></div>
                    <div class="item"><span class="label">Estudiante 2:</span> <c:out value="${row.est2_nombre}"/></div>
                  </div>
                  <div class="col-md-6">
                    <div class="item"><span class="label">Director:</span>  <c:out value="${row.dir_nombre}"/></div>
                    <div class="item"><span class="label">Evaluador:</span> <c:out value="${row.eva_nombre}"/></div>
                  </div>
                </div>

                <hr/>

                <div class="row">
                  <div class="col-md-6">
                    <div class="item"><span class="label">Link de proyecto:</span>
                      <c:choose>
                        <c:when test="${empty row.link_proyecto}">—</c:when>
                        <c:otherwise><a href="${row.link_proyecto}" target="_blank" rel="noopener"><c:out value="${row.link_proyecto}"/></a></c:otherwise>
                      </c:choose>
                    </div>
                  </div>
                </div>

              </div>
            </div>

            <!-- Observaciones -->
            <div class="card mb-3">
              <div class="card-header py-2"><strong>Observaciones</strong></div>
              <div class="card-body">
                <div class="mb-3">
                  <div class="label">Del estudiante:</div>
                  <div class="border rounded p-2" style="white-space:pre-wrap;">
                    <c:out value="${empty inf.obs_estudiante ? '—' : inf.obs_estudiante}"/>
                  </div>
                </div>
                <div class="mb-3">
                  <div class="label">Del director:</div>
                  <div class="border rounded p-2" style="white-space:pre-wrap;">
                    <c:out value="${empty inf.obs_director ? '—' : inf.obs_director}"/>
                  </div>
                </div>
                <div>
                  <div class="label">Del evaluador:</div>
                  <div class="border rounded p-2" style="white-space:pre-wrap;">
                    <c:out value="${empty inf.obs_evaluador ? '—' : inf.obs_evaluador}"/>
                  </div>
                </div>
              </div>
            </div>

            <!-- Gestionar -->
            <c:set var="puedeGestionar" value="${row.estado_fk == 3 || row.estado_fk == 4}" />
            <c:choose>
              <c:when test="${accion == 'gestionar' && puedeGestionar}">
                <form method="post" action="gestionar_proyecto.jsp?id_usuario=${idEst}" class="card">
                  <div class="card-header py-2"><strong>Gestionar (estado permite edición)</strong></div>
                  <div class="card-body">
                    <input type="hidden" name="accion" value="guardar"/>
                    <input type="hidden" name="id_usuario" value="${idEst}"/>

                    <div class="form-group">
                      <label for="link_proyecto">Link de proyecto</label>
                      <input type="url" class="form-control" id="link_proyecto" name="link_proyecto"
                             value="${row.link_proyecto}" placeholder="https://..."/>
                      <small class="form-text text-muted">Repositorio, Drive, o URL de entrega del proyecto.</small>
                    </div>

                    <div class="form-group mb-0">
                      <label for="obs_estudiante">Observaciones del estudiante</label>
                      <textarea class="form-control" id="obs_estudiante" name="obs_estudiante" rows="4"
                                placeholder="Describe avances, bloqueos o notas relevantes."><c:out value="${inf.obs_estudiante}"/></textarea>
                    </div>
                  </div>
                  <div class="card-footer d-flex justify-content-end">
                    <button type="submit" class="btn btn-primary-uts">
                      <i class="fas fa-save mr-1"></i> Guardar cambios
                    </button>
                  </div>
                </form>
              </c:when>

              <c:otherwise>
                <c:choose>
                  <c:when test="${puedeGestionar}">
                    <form method="get" class="d-flex">
                      <input type="hidden" name="id_usuario" value="${idEst}"/>
                      <input type="hidden" name="accion" value="gestionar"/>
                      <button type="submit" class="btn btn-outline-secondary">
                        <i class="fas fa-edit mr-1"></i> Gestionar
                      </button>
                    </form>
                  </c:when>
                  <c:otherwise>
                    <div class="alert alert-secondary mb-0">
                      <i class="fas fa-lock mr-1"></i>
                      Este estado solo permite visualización. No es posible editar.
                    </div>
                  </c:otherwise>
                </c:choose>
              </c:otherwise>
            </c:choose>
            <div class="text-right mt-3">
              <a class="btn btn-sm btn-outline-secondary" href="index_est.jsp?id_usuario=${idEst}">
                <i class="fas fa-arrow-left mr-1"></i> Volver al inicio estudiante
              </a>
            </div>

          </c:otherwise>
        </c:choose>
      </c:if>

    </div>
  </section>
</main>

<footer class="container my-4 text-muted small">
  <i class="fas fa-shield-alt mr-1"></i> Sistema Seguro © 2025 — Universidad
</footer>

<script src="https://code.jquery.com/jquery-3.5.1.slim.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/popper.js@1.16.1/dist/umd/popper.min.js"></script>
<script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
</body>
</html>
