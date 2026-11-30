<?php
/**
 * Plugin Name: IAW · Feeds de la red del aula
 * Description: Permite que el bloque RSS lea canales de equipos de la red local del aula
 *              (192.168.0.0/16). Por seguridad (SSRF), WordPress rechaza por defecto las
 *              peticiones a IP privadas que no sean el propio sitio.
 */
add_filter( 'http_request_host_is_external', function ( $externo, $host ) {
	return $externo || (bool) preg_match( '/^192\.168\.\d{1,3}\.\d{1,3}$/', $host );
}, 10, 2 );
