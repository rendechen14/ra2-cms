<?php
/**
 * Plugin Name: IAW · Feeds de la red del aula
 * Description: (1) Permite que el bloque RSS lea canales de equipos de la red local del aula
 *              (192.168.0.0/16). Por seguridad (SSRF), WordPress rechaza por defecto las
 *              peticiones a IP privadas que no sean el propio sitio. (2) Corrige el enlace
 *              relativo del icono RSS del pie.
 */
add_filter( 'http_request_host_is_external', function ( $externo, $host ) {
	return $externo || (bool) preg_match( '/^192\.168\.\d{1,3}\.\d{1,3}$/', $host );
}, 10, 2 );

/**
 * El bloque «Iconos sociales» antepone https:// a las rutas relativas, de modo que
 * el icono RSS del pie (/feed/) acababa enlazando a «https:///feed/». Se deja la
 * ruta relativa para que funcione igual en el aula (localhost / IP) y en Codespaces.
 */
add_filter( 'render_block_core/social-link', function ( $html ) {
	return str_replace( 'href="https:///', 'href="/', $html );
} );
