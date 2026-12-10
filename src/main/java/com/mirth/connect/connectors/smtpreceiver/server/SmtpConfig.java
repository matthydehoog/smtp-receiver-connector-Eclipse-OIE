/*
 * This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0.
 * If a copy of the MPL was not distributed with this file, You can obtain one at
 * https://mozilla.org/MPL/2.0/.
 */

package com.mirth.connect.connectors.smtpreceiver.server;

import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import javax.net.ssl.SSLContext;

/** Everything the SMTP server needs to know. Independent of the engine, so it can be tested on its own. */
public class SmtpConfig {
    public enum TlsMode {
        NONE, STARTTLS, IMPLICIT
    }

    /** Address to bind to; null or empty means all interfaces. */
    public String bindHost = "0.0.0.0";
    public int port = 2525;
    /** Name used in the greeting. */
    public String hostname = "localhost";

    public boolean requireAuthentication = false;
    /** username to password. */
    public Map<String, String> users = Collections.emptyMap();

    /**
     * Addresses (a@example.org) and domains (@example.org) in lower case. Mail for any other recipient is refused.
     * Empty means every recipient is accepted.
     */
    public List<String> acceptedRecipients = Collections.emptyList();

    public TlsMode tlsMode = TlsMode.NONE;
    public SSLContext sslContext;

    /** Bytes; 0 means no limit. */
    public long maxMessageBytes = 25L * 1024 * 1024;
    public int maxConnections = 10;
    public int maxRecipients = 100;
    /** Milliseconds a client may stay silent. */
    public int timeoutMillis = 120000;

    /** True when mail for this address may be taken in. Case is ignored; a domain entry matches that domain only, not its subdomains. */
    public boolean acceptsRecipient(String address) {
        if (acceptedRecipients.isEmpty()) {
            return true;
        }
        String lower = address.toLowerCase(Locale.ROOT);
        int at = lower.lastIndexOf('@');
        String domain = at >= 0 ? lower.substring(at) : null;
        for (String entry : acceptedRecipients) {
            if (entry.startsWith("@") ? entry.equals(domain) : entry.equals(lower)) {
                return true;
            }
        }
        return false;
    }

    public boolean authenticationPossible() {
        return !users.isEmpty();
    }
}
