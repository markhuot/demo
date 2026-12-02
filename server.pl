#!/usr/bin/env perl
# Minimal "Hello, world!" web server using only Perl core modules.
# Usage: perl server.pl [port]   (default port: $PORT or 8080)
use strict;
use warnings;
use IO::Socket::INET;

my $port = shift // $ENV{PORT} // 8080;

my $server = IO::Socket::INET->new(
    LocalAddr => '0.0.0.0',
    LocalPort => $port,
    Proto     => 'tcp',
    Listen    => 10,
    ReuseAddr => 1,
) or die "Cannot listen on port $port: $!\n";

$| = 1;
print "Listening on http://localhost:$port\n";

my $body = "<!doctype html><html><head><meta charset=\"utf-8\"><title>Hello</title></head>"
         . "<body><h1>Hello, world!</h1></body></html>\n";

while (my $client = $server->accept) {
    # Read the request line and headers; we answer every path the same way.
    my $request = <$client> // '';
    while (my $line = <$client>) {
        last if $line =~ /^\r?\n$/;
    }
    print scalar(localtime), " $request" if $request;

    print $client "HTTP/1.1 200 OK\r\n",
                  "Content-Type: text/html; charset=utf-8\r\n",
                  "Content-Length: ", length($body), "\r\n",
                  "Connection: close\r\n",
                  "\r\n",
                  $body;
    close $client;
}
