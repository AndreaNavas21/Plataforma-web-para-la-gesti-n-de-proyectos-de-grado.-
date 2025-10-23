<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<%-- ===================== ACCIONES (CREATE / UPDATE / DELETE) ===================== --%>
<c:if test="${not empty param.action}">
    <c:choose>
        <c:when test="${param.action eq 'create'
                        and not empty param.usuario
                        and not empty param.contrasena
                        and not empty param.id_rol}">
            <sql:update dataSource="${db}">
                INSERT INTO usuarios (usuario, nombre, apellido, contrasena, id_rol)
                VALUES ( ?, ?, ?, ?, ?)
                <sql:param value="${param.usuario}" />
                <sql:param value="${param.nombre}" />
                <sql:param value="${param.apellido}" />
                <sql:param value="${param.contrasena}" />
                <sql:param value="${param.id_rol}" />
            </sql:update>
            <c:redirect url="/administrador/index_admin.jsp"/>
        </c:when>

        <c:when test="${param.action eq 'update' and not empty param.id_usuario}">
            <sql:update dataSource="${db}">
                UPDATE usuarios
                SET usuario = ?,
                    nombre  = ?,
                    apellido = ?,
                    id_rol = ?,
                    contrasena = CASE WHEN ? = '' THEN contrasena ELSE ? END
                WHERE id_usuario = ?
                <sql:param value="${param.usuario}" />
                <sql:param value="${param.nombre}" />
                <sql:param value="${param.apellido}" />
                <sql:param value="${param.id_rol}" />
                <sql:param value="${param.contrasena}" />
                <sql:param value="${param.contrasena}" />
                <sql:param value="${param.id_usuario}" />
            </sql:update>
            <c:redirect url="/administrador/index_admin.jsp"/>
        </c:when>

        <c:when test="${param.action eq 'delete' and not empty param.id_usuario}">
            <sql:update dataSource="${db}">
                DELETE FROM usuarios WHERE id_usuario = ?
                <sql:param value="${param.id_usuario}" />
            </sql:update>
            <c:redirect url="/administrador/index_admin.jsp"/>
        </c:when>

        <c:otherwise>
            <c:set var="mensajeError" value="Parámetros insuficientes o acción no válida." scope="request"/>
        </c:otherwise>
    </c:choose>
</c:if>
<%-- ===================== /ACCIONES ===================== --%>

<%-- ===================== DATOS PARA RENDER ===================== --%>
<sql:query var="roles" dataSource="${db}">
    SELECT id_rol, nombre_rol
    FROM roles
    ORDER BY nombre_rol ASC
</sql:query>

<sql:query var="usuarios" dataSource="${db}">
    SELECT u.id_usuario, u.usuario, u.nombre, u.apellido,
           r.id_rol, r.nombre_rol
    FROM usuarios u
    INNER JOIN roles r ON u.id_rol = r.id_rol
    ORDER BY u.id_usuario DESC
</sql:query>
<%-- ===================== /DATOS ===================== --%>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Administrador — Gestión de Usuarios</title>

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
      background:var(--bg-soft); color:var(--text-dark); margin:0;
    }
    .topbar{background:#fff;border-bottom:4px solid var(--uts-primary)}
    .brand-lockup{display:flex;align-items:center;gap:.75rem;font-weight:700;letter-spacing:.2px}
    .brand-badge{width:40px;height:40px;border-radius:6px;background:var(--uts-primary);display:flex;align-items:center;justify-content:center;color:#23310b}
    .brand-title small{display:block;font-weight:500;color:#6c757d;letter-spacing:.3px}
    .wrap{min-height:calc(100vh - 56px - 56px);padding:2rem 1rem}
    .panel{background:#fff;border:1px solid #e9ecef;border-radius:.75rem;box-shadow:0 8px 24px rgba(0,0,0,.06);overflow:hidden}
    .panel-head{padding:1.25rem 1.25rem 1rem;border-bottom:1px solid #eef0f2;background-image:linear-gradient(180deg,#fff,#fbfcfd)}
    .panel-kicker{display:inline-block;font-size:.75rem;font-weight:600;color:#596068;text-transform:uppercase;letter-spacing:.08em;margin-bottom:.25rem}
    .panel-title{font-size:1.25rem;font-weight:700;margin-bottom:0}
    .panel-accent{height:4px;background:var(--uts-primary)}
    .panel-body{padding:1.25rem}
    .form-label{font-weight:600;margin-bottom:.35rem}
    .btn-primary-uts{display:inline-flex;align-items:center;justify-content:center;padding:.6rem .9rem;font-weight:700;background:#1f2a1c;border:none;border-radius:.5rem;color:#fff;transition:transform .06s ease,box-shadow .2s ease,background .2s ease}
    .btn-primary-uts:hover{transform:translateY(-1px);box-shadow:0 10px 20px rgba(0,0,0,.08);background:#27341f;color:#fff;text-decoration:none}
    .btn-ghost{background:#fff;border:1px solid #e3e6ea;border-radius:.5rem;padding:.5rem .75rem;font-weight:600}
    .alert{border:1px solid #e9ecef;border-left:6px solid var(--uts-primary);border-radius:.5rem}
    .site-footer{background:#fff;border-top:1px solid #e9ecef;color:#6c757d}
    .muted{color:#8a8f96}
    table input, table select{min-width:140px}
    .table thead th{white-space:nowrap}
  </style>
</head>
<body>

  <!-- Topbar -->
  <header class="topbar">
    <div class="container d-flex align-items-center justify-content-between py-2">
      <div class="brand-lockup">
        <div class="brand-badge"><i class="fas fa-users-cog"></i></div>
        <div class="brand-title">
          <span>Panel de Administración</span>
          <small>Gestión de Usuarios</small>
        </div>
      </div>

      <div class="d-flex align-items-center">
        <form action="../index.jsp" method="get" class="mb-0">
          <button type="submit" class="btn-ghost">
            <i class="fas fa-sign-out-alt mr-1"></i> Cerrar sesión
          </button>
        </form>
      </div>
    </div>
  </header>

  <main class="wrap">
    <div class="container">
      <section class="panel mb-4">
        <div class="panel-head">
          <span class="panel-kicker">Usuarios</span>
          <h1 class="panel-title">Crear nuevo usuario</h1>
        </div>
        <div class="panel-accent"></div>
        <div class="panel-body">
          <c:if test="${not empty mensajeError}">
            <div class="alert alert-danger mb-3" role="alert">
              <i class="fas fa-exclamation-circle mr-2"></i>
              <c:out value="${mensajeError}"/>
            </div>
          </c:if>

          <form action="index_admin.jsp" method="post" class="mb-0">
            <input type="hidden" name="action" value="create"/>
            <div class="form-row">
              <div class="form-group col-md-3">
                <label class="form-label" for="c_usuario">Usuario</label>
                <input id="c_usuario" name="usuario" class="form-control" required />
              </div>
              <div class="form-group col-md-3">
                <label class="form-label" for="c_nombre">Nombre</label>
                <input id="c_nombre" name="nombre" class="form-control" />
              </div>
              <div class="form-group col-md-3">
                <label class="form-label" for="c_apellido">Apellido</label>
                <input id="c_apellido" name="apellido" class="form-control" />
              </div>
            </div>

            <div class="form-row">
              <div class="form-group col-md-4">
                <label class="form-label" for="c_contrasena">Contraseña</label>
                <input id="c_contrasena" name="contrasena" type="password" class="form-control" required />
              </div>
              <div class="form-group col-md-4">
                <label class="form-label" for="c_idrol">Rol</label>
                <select id="c_idrol" name="id_rol" class="form-control" required>
                  <option value="">Seleccione...</option>
                  <c:forEach var="r" items="${roles.rows}">
                    <option value="${r.id_rol}"><c:out value="${r.nombre_rol}"/></option>
                  </c:forEach>
                </select>
              </div>
              <div class="form-group col-md-4 d-flex align-items-end">
                <button type="submit" class="btn-primary-uts w-100">
                  <i class="fas fa-user-plus mr-2"></i> Guardar usuario
                </button>
              </div>
            </div>
          </form>
        </div>
      </section>

      <section class="panel">
        <div class="panel-head">
          <span class="panel-kicker">Usuarios</span>
          <h2 class="panel-title">Listado y edición rápida</h2>
        </div>
        <div class="panel-accent"></div>
        <div class="panel-body">
          <div class="table-responsive">
            <table class="table table-sm table-hover mb-0">
              <thead class="thead-light">
                <tr>
                  <th>ID</th>
                  <th>Usuario</th>
                  <th>Nombre</th>
                  <th>Apellido</th>
                  <th>Rol</th>
                  <th>Contraseña (dejar vacío para no cambiar)</th>
                  <th style="min-width:180px;">Acciones</th>
                </tr>
              </thead>
              <tbody>
                <c:forEach var="u" items="${usuarios.rows}">
                  <tr>
                    <td><c:out value="${u.id_usuario}"/></td>
                    <td>
                      <form action="index_admin.jsp" method="post" class="mb-0">
                        <input type="hidden" name="action" value="update"/>
                        <input type="hidden" name="id_usuario" value="${u.id_usuario}"/>
                        <input name="usuario" class="form-control form-control-sm" value="${u.usuario}" required />
                    </td>
                    <td>
                        <input name="nombre" class="form-control form-control-sm" value="${u.nombre}" />
                    </td>
                    <td>
                        <input name="apellido" class="form-control form-control-sm" value="${u.apellido}" />
                    </td>
                    <td>
                        <select name="id_rol" class="form-control form-control-sm">
                          <c:forEach var="r" items="${roles.rows}">
                            <option value="${r.id_rol}" <c:if test="${r.id_rol == u.id_rol}">selected</c:if>>
                              <c:out value="${r.nombre_rol}"/>
                            </option>
                          </c:forEach>
                        </select>
                    </td>
                    <td>
                        <input name="contrasena" type="password" class="form-control form-control-sm" placeholder="(sin cambio)"/>
                    </td>
                    <td class="d-flex">
                        <button type="submit" class="btn btn-sm btn-success mr-2">
                          <i class="fas fa-save mr-1"></i> Guardar
                        </button>
                      </form>

                      <form action="index_admin.jsp" method="post" class="mb-0" onsubmit="return confirm('¿Eliminar este usuario?');">
                        <input type="hidden" name="action" value="delete"/>
                        <input type="hidden" name="id_usuario" value="${u.id_usuario}"/>
                        <button type="submit" class="btn btn-sm btn-danger">
                          <i class="fas fa-trash-alt mr-1"></i> Eliminar
                        </button>
                      </form>
                    </td>
                  </tr>
                </c:forEach>
              </tbody>
            </table>
          </div>
        </div>
      </section>

    </div>
  </main>

  <footer class="site-footer">
    <div class="container d-flex flex-column flex-md-row align-items-center justify-content-between py-3">
      <div class="small">
        <i class="fas fa-shield-alt mr-1"></i>
        Panel Admin © 2025 — Universidad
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
