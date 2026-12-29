<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<html xmlns:v>
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta HTTP-EQUIV="Pragma" CONTENT="no-cache">
<meta HTTP-EQUIV="Expires" CONTENT="-1">
<link rel="shortcut icon" href="images/favicon.png">
<link rel="icon" href="images/favicon.png">
<title><#Web_Title#> - XD6 Network</title>
<link rel="stylesheet" type="text/css" href="index_style.css">
<link rel="stylesheet" type="text/css" href="form_style.css">
<script language="JavaScript" type="text/javascript" src="/js/jquery.js"></script>
<script language="JavaScript" type="text/javascript" src="/state.js"></script>
<script language="JavaScript" type="text/javascript" src="/general.js"></script>
<script language="JavaScript" type="text/javascript" src="/validator.js"></script>
<script language="JavaScript" type="text/javascript" src="/popup.js"></script>
<script language="JavaScript" type="text/javascript" src="/help.js"></script>
<script language="JavaScript" type="text/javascript" src="/js/httpApi.js"></script>
<script>
/* Settings for the network extras of /usr/sbin/xd6-extras: Tailscale, DNS
   filtering, DNS over HTTPS, the IP blocklist, DHCP reservations as CSV and
   firmware updates. */

var xd6_status = ["xd6_ts_last", "xd6_ts_url", "xd6_adb_last", "xd6_doh_last", "xd6_shd_last", "xd6_upd_last"];
var name_re = /^[A-Za-z0-9_-]+(\.[A-Za-z0-9_-]+)+$/;
var net_re = /^(\d{1,3}\.){3}\d{1,3}(\/\d{1,2})?$/;
var dhcp_max = ((isSupport("MaxRule_extend_limit") != "") ? isSupport("MaxRule_extend_limit") : 64);

function initial() {
	show_menu();
	document.form.xd6_adb_list.value = "<% nvram_get("xd6_adb_list"); %>";
	document.form.xd6_doh_server.value = "<% nvram_get("xd6_doh_server"); %>";
	document.form.xd6_shd_level.value = "<% nvram_get("xd6_shd_level"); %>";
	document.getElementById("adb_allow").value = document.form.xd6_adb_allow.value.split(" ").join("\n");
	document.getElementById("shd_allow").value = document.form.xd6_shd_allow.value.split(" ").join("\n");
	show_custom();
	show_status();
	setInterval(show_status, 5000);
}

function show_custom() {
	document.getElementById("adb_url_row").style.display =
		(document.form.xd6_adb_list.value == "custom") ? "" : "none";
	document.getElementById("doh_stamp_row").style.display =
		(document.form.xd6_doh_server.value == "custom") ? "" : "none";
}

/* The scripts work in the background, so the results are read again here. */
function show_status() {
	var v = httpApi.nvramGet(xd6_status, true);
	for (var i = 0; i < xd6_status.length; i++) {
		var el = document.getElementById(xd6_status[i]);
		if (el)
			el.innerHTML = v[xd6_status[i]] || "";
	}
	/* The link is shown through a scratch element, which decodes the
	   character references that httpd puts in the value. */
	var scratch = document.createElement("textarea");
	scratch.innerHTML = v.xd6_ts_url || "";
	var url = scratch.value;
	var link = document.getElementById("ts_link");
	if (/^https:\/\/[A-Za-z0-9.\/_-]+$/.test(url)) {
		link.href = url;
		link.innerHTML = url;
		link.style.display = "";
	} else {
		link.style.display = "none";
	}
}

/* textarea with one entry per line -> hidden field with spaces */
function pack(id, field, re, what) {
	var out = [];
	var lines = document.getElementById(id).value.split(/[\s,]+/);
	for (var i = 0; i < lines.length; i++) {
		if (lines[i] == "")
			continue;
		if (!re.test(lines[i])) {
			alert(what + ": \"" + lines[i] + "\" is not valid.");
			document.getElementById(id).focus();
			return false;
		}
		out.push(lines[i]);
	}
	if (out.join(" ").length > 1000) {
		alert(what + ": the list is too long.");
		return false;
	}
	field.value = out.join(" ");
	return true;
}

function collect() {
	if (!pack("adb_allow", document.form.xd6_adb_allow, name_re, "Names never blocked") ||
	    !pack("shd_allow", document.form.xd6_shd_allow, net_re, "Addresses never blocked"))
		return false;

	if (document.form.xd6_adb_list.value == "custom" &&
	    !/^https?:\/\/[^\/\s]+\/\S*$/.test(document.form.xd6_adb_url.value)) {
		alert("The list URL must start with http:// or https://");
		document.form.xd6_adb_url.focus();
		return false;
	}
	if (document.form.xd6_doh_server.value == "custom" &&
	    !/^sdns:\/\/[A-Za-z0-9_-]+( sdns:\/\/[A-Za-z0-9_-]+)*$/.test(document.form.xd6_doh_stamp.value)) {
		alert("Enter one or more sdns:// stamps, separated by spaces.");
		document.form.xd6_doh_stamp.focus();
		return false;
	}
	return true;
}

/* extra: rc action to run after the settings are saved, or "" */
function applyRule(extra) {
	if (!collect())
		return false;

	document.form.action_script.value = "restart_xd6apply" + (extra ? ";" + extra : "");
	showLoading();
	document.form.submit();
}

function installFirmware() {
	if (confirm("Download the newest release, verify it and flash it?\n\nThe router restarts and the network is down for a few minutes. Do not cut the power."))
		applyRule("start_xd6updinstall");
}

/* DHCP reservations are stored as <MAC>IP>DNS>hostname */
function exportDhcp() {
	var list = decodeURIComponent(httpApi.nvramCharToAscii(["dhcp_staticlist"], true).dhcp_staticlist);
	var csv = "MAC,IP,DNS,Hostname\r\n";
	var rows = list.split("<");
	for (var i = 0; i < rows.length; i++) {
		if (rows[i] == "")
			continue;
		var c = rows[i].split(">");
		csv += [c[0], c[1] || "", c[2] || "", c[3] || ""].join(",") + "\r\n";
	}
	var a = document.createElement("a");
	a.href = URL.createObjectURL(new Blob([csv], {type: "text/csv"}));
	a.download = "dhcp-reservations.csv";
	document.body.appendChild(a);
	a.click();
	document.body.removeChild(a);
}

function importDhcp() {
	var file = document.getElementById("dhcp_file").files[0];
	if (!file) {
		alert("Choose a CSV file first.");
		return;
	}
	var reader = new FileReader();
	reader.onload = function() {
		var ip_re = /^(25[0-5]|2[0-4]\d|1?\d?\d)(\.(25[0-5]|2[0-4]\d|1?\d?\d)){3}$/;
		var mac_re = /^([0-9A-F]{2}:){5}[0-9A-F]{2}$/;
		var host_re = /^[A-Za-z0-9]([A-Za-z0-9-]{0,30}[A-Za-z0-9])?$/;
		var lines = reader.result.split(/\r?\n/);
		var list = "", count = 0, seen = {};
		for (var i = 0; i < lines.length; i++) {
			var line = lines[i].replace(/^\s+|\s+$/g, "");
			if (line == "" || /^mac[,;]/i.test(line))
				continue;
			var c = line.split(/\s*[,;]\s*/);
			var mac = c[0].toUpperCase().replace(/-/g, ":");
			var ip = c[1] || "", dns = c[2] || "", host = c[3] || "";
			var where = "Line " + (i + 1) + ": ";
			if (!mac_re.test(mac)) { alert(where + "bad MAC address."); return; }
			if (!ip_re.test(ip)) { alert(where + "bad IP address."); return; }
			if (dns != "" && !ip_re.test(dns)) { alert(where + "bad DNS address."); return; }
			if (host != "" && !host_re.test(host)) { alert(where + "bad host name."); return; }
			if (seen[mac] || seen[ip]) { alert(where + "the MAC or IP address is listed twice."); return; }
			seen[mac] = seen[ip] = 1;
			list += "<" + mac + ">" + ip + ">" + dns + ">" + host;
			count++;
		}
		if (count == 0) { alert("No reservations found in the file."); return; }
		if (count > dhcp_max) { alert("The file has " + count + " reservations. The limit is " + dhcp_max + "."); return; }
		if (!confirm("Replace all current DHCP reservations with the " + count + " from this file?"))
			return;
		document.dhcpform.dhcp_staticlist.value = list;
		showLoading();
		document.dhcpform.submit();
	};
	reader.readAsText(file);
}
</script>
</head>

<body onload="initial();" onunLoad="return unload_body();" class="bg">
<div id="TopBanner"></div>
<div id="Loading" class="popup_bg"></div>

<iframe name="hidden_frame" id="hidden_frame" src="" width="0" height="0" frameborder="0"></iframe>
<form method="post" name="dhcpform" action="/start_apply.htm" target="hidden_frame">
<input type="hidden" name="current_page" value="Tools_XD6Net.asp">
<input type="hidden" name="next_page" value="Tools_XD6Net.asp">
<input type="hidden" name="modified" value="0">
<input type="hidden" name="action_mode" value="apply">
<input type="hidden" name="action_script" value="restart_dnsmasq">
<input type="hidden" name="action_wait" value="5">
<input type="hidden" name="dhcp_static_x" value="1">
<input type="hidden" name="dhcp_staticlist" value="">
</form>
<form method="post" name="form" id="ruleForm" action="/start_apply.htm" target="hidden_frame">
<input type="hidden" name="current_page" value="Tools_XD6Net.asp">
<input type="hidden" name="next_page" value="Tools_XD6Net.asp">
<input type="hidden" name="modified" value="0">
<input type="hidden" name="action_mode" value="apply">
<input type="hidden" name="action_script" value="restart_xd6apply">
<input type="hidden" name="action_wait" value="5">
<input type="hidden" name="first_time" value="">
<input type="hidden" name="SystemCmd" value="">
<input type="hidden" name="preferred_lang" id="preferred_lang" value="<% nvram_get("preferred_lang"); %>">
<input type="hidden" name="firmver" value="<% nvram_get("firmver"); %>">
<input type="hidden" name="xd6_adb_allow" value="<% nvram_get("xd6_adb_allow"); %>">
<input type="hidden" name="xd6_shd_allow" value="<% nvram_get("xd6_shd_allow"); %>">
<table class="content" align="center" cellpadding="0" cellspacing="0">
  <tr>
    <td width="17">&nbsp;</td>
    <td valign="top" width="202">
      <div id="mainMenu"></div>
      <div id="subMenu"></div></td>
    <td valign="top">
        <div id="tabMenu" class="submenuBlock"></div>

      <table width="98%" border="0" align="left" cellpadding="0" cellspacing="0">
        <tr>
          <td valign="top">
            <table width="760px" border="0" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3"  class="FormTitle" id="FormTitle">
                <tbody>
                <tr bgcolor="#4D595D">
                <td valign="top">
			<div>&nbsp;</div>
			<div class="formfonttitle"><#menu5_6#> - XD6 Network</div>
			<div style="margin:10px 0 10px 5px;" class="splitLine"></div>
			<div class="formfontdesc">Network extras built into this XD6 firmware. Everything is off until you turn it on. Lists and login state are kept in /jffs/xd6.</div>

				<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:8px;">
					<thead>
						<tr>
							<td colspan="2">Tailscale</td>
						</tr>
					</thead>
					<tr>
						<th>Enable Tailscale</th>
						<td>
							<input type="radio" name="xd6_ts_enable" class="input" value="1" <% nvram_match_x("", "xd6_ts_enable", "1", "checked"); %>><#checkbox_Yes#>
							<input type="radio" name="xd6_ts_enable" class="input" value="0" <% nvram_match_x("", "xd6_ts_enable", "0", "checked"); %>><#checkbox_No#>
						</td>
					</tr>
					<tr>
						<th>Offer the LAN to the tailnet (subnet router)</th>
						<td>
							<input type="radio" name="xd6_ts_routes" class="input" value="1" <% nvram_match_x("", "xd6_ts_routes", "1", "checked"); %>><#checkbox_Yes#>
							<input type="radio" name="xd6_ts_routes" class="input" value="0" <% nvram_match_x("", "xd6_ts_routes", "0", "checked"); %>><#checkbox_No#>
							<br><span>The route has to be approved once in the Tailscale admin console.</span>
						</td>
					</tr>
					<tr>
						<th>Offer this router as an exit node</th>
						<td>
							<input type="radio" name="xd6_ts_exit" class="input" value="1" <% nvram_match_x("", "xd6_ts_exit", "1", "checked"); %>><#checkbox_Yes#>
							<input type="radio" name="xd6_ts_exit" class="input" value="0" <% nvram_match_x("", "xd6_ts_exit", "0", "checked"); %>><#checkbox_No#>
						</td>
					</tr>
					<tr>
						<th>Auth key (optional)</th>
						<td>
							<input type="password" maxlength="128" class="input_32_table" name="xd6_ts_key" value="<% nvram_get("xd6_ts_key"); %>" autocomplete="new-password" autocorrect="off" autocapitalize="off">
							<br><span>Leave empty to log in with the link shown under Status.</span>
						</td>
					</tr>
					<tr>
						<th>Status</th>
						<td>
							<span id="xd6_ts_last"><% nvram_get("xd6_ts_last"); %></span>
							<a id="ts_link" href="" target="_blank" rel="noopener" style="display:none; margin-left:10px; text-decoration:underline;"></a>
							<input type="button" class="button_gen" style="margin-left:10px;" onclick="applyRule('start_xd6tslogout');" value="Log out">
						</td>
					</tr>
				</table>
				<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:8px;">
					<thead>
						<tr>
							<td colspan="2">Ad and tracker blocking (DNS)</td>
						</tr>
					</thead>
					<tr>
						<th>Enable blocking</th>
						<td>
							<input type="radio" name="xd6_adb_enable" class="input" value="1" <% nvram_match_x("", "xd6_adb_enable", "1", "checked"); %>><#checkbox_Yes#>
							<input type="radio" name="xd6_adb_enable" class="input" value="0" <% nvram_match_x("", "xd6_adb_enable", "0", "checked"); %>><#checkbox_No#>
							<br><span>Works for devices that use the router as their DNS server.</span>
						</td>
					</tr>
					<tr>
						<th>List</th>
						<td>
							<select name="xd6_adb_list" class="input_option" onchange="show_custom();">
								<option value="light">HaGeZi Light (about 100,000 names)</option>
								<option value="normal">HaGeZi Normal (about 200,000 names)</option>
								<option value="pro">HaGeZi Pro (about 240,000 names)</option>
								<option value="custom">Custom URL</option>
							</select>
						</td>
					</tr>
					<tr id="adb_url_row">
						<th>List URL</th>
						<td>
							<input type="text" maxlength="255" class="input_32_table" name="xd6_adb_url" value="<% nvram_get("xd6_adb_url"); %>" placeholder="https://example.com/hosts.txt" autocorrect="off" autocapitalize="off">
							<br><span>hosts, dnsmasq, adblock or plain domain format</span>
						</td>
					</tr>
					<tr>
						<th>Names never blocked</th>
						<td>
							<textarea id="adb_allow" rows="3" class="textarea_ssh_table" style="width:98%;" autocorrect="off" autocapitalize="off" spellcheck="false"></textarea>
							<br><span>One name per line</span>
						</td>
					</tr>
					<tr>
						<th>Status</th>
						<td>
							<span id="xd6_adb_last"><% nvram_get("xd6_adb_last"); %></span>
							<input type="button" class="button_gen" style="margin-left:10px;" onclick="applyRule('start_xd6adbupdate');" value="Save and update now">
						</td>
					</tr>
				</table>
				<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:8px;">
					<thead>
						<tr>
							<td colspan="2">DNS over HTTPS</td>
						</tr>
					</thead>
					<tr>
						<th>Enable DNS over HTTPS</th>
						<td>
							<input type="radio" name="xd6_doh_enable" class="input" value="1" <% nvram_match_x("", "xd6_doh_enable", "1", "checked"); %>><#checkbox_Yes#>
							<input type="radio" name="xd6_doh_enable" class="input" value="0" <% nvram_match_x("", "xd6_doh_enable", "0", "checked"); %>><#checkbox_No#>
							<br><span>For the router's own resolver. Not used while DNS Privacy (DNS over TLS) is enabled on the WAN page.</span>
						</td>
					</tr>
					<tr>
						<th>Provider</th>
						<td>
							<select name="xd6_doh_server" class="input_option" onchange="show_custom();">
								<option value="cloudflare">Cloudflare</option>
								<option value="quad9">Quad9 (blocks malware)</option>
								<option value="google">Google</option>
								<option value="adguard">AdGuard (blocks ads)</option>
								<option value="mullvad">Mullvad</option>
								<option value="custom">Custom stamp</option>
							</select>
						</td>
					</tr>
					<tr id="doh_stamp_row">
						<th>Stamp</th>
						<td>
							<input type="text" maxlength="1000" class="input_32_table" name="xd6_doh_stamp" value="<% nvram_get("xd6_doh_stamp"); %>" placeholder="sdns://..." autocorrect="off" autocapitalize="off">
						</td>
					</tr>
					<tr>
						<th>Status</th>
						<td>
							<span id="xd6_doh_last"><% nvram_get("xd6_doh_last"); %></span>
						</td>
					</tr>
				</table>
				<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:8px;">
					<thead>
						<tr>
							<td colspan="2">IP blocklist</td>
						</tr>
					</thead>
					<tr>
						<th>Block addresses on public blocklists</th>
						<td>
							<input type="radio" name="xd6_shd_enable" class="input" value="1" <% nvram_match_x("", "xd6_shd_enable", "1", "checked"); %>><#checkbox_Yes#>
							<input type="radio" name="xd6_shd_enable" class="input" value="0" <% nvram_match_x("", "xd6_shd_enable", "0", "checked"); %>><#checkbox_No#>
							<br><span>IPv4 traffic from and to listed addresses is dropped on the WAN side.</span>
						</td>
					</tr>
					<tr>
						<th>Lists</th>
						<td>
							<select name="xd6_shd_level" class="input_option">
								<option value="1">FireHOL level 1 (few false positives)</option>
								<option value="2">FireHOL level 1 and 2 (recent attackers too)</option>
							</select>
						</td>
					</tr>
					<tr>
						<th>Addresses never blocked</th>
						<td>
							<textarea id="shd_allow" rows="3" class="textarea_ssh_table" style="width:98%;" autocorrect="off" autocapitalize="off" spellcheck="false"></textarea>
							<br><span>One address or network (1.2.3.0/24) per line</span>
						</td>
					</tr>
					<tr>
						<th>Status</th>
						<td>
							<span id="xd6_shd_last"><% nvram_get("xd6_shd_last"); %></span>
							<input type="button" class="button_gen" style="margin-left:10px;" onclick="applyRule('start_xd6shdupdate');" value="Save and update now">
						</td>
					</tr>
				</table>
				<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:8px;">
					<thead>
						<tr>
							<td colspan="2">DHCP reservations</td>
						</tr>
					</thead>
					<tr>
						<th>Export</th>
						<td>
							<input type="button" class="button_gen" onclick="exportDhcp();" value="Save as CSV">
						</td>
					</tr>
					<tr>
						<th>Import</th>
						<td>
							<input type="file" id="dhcp_file" accept=".csv,text/csv" class="input" style="color:#FFCC00;">
							<input type="button" class="button_gen" style="margin-left:10px;" onclick="importDhcp();" value="Import">
							<br><span>Columns: MAC,IP,DNS,Hostname. The file replaces the whole list.</span>
						</td>
					</tr>
				</table>
				<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:8px;">
					<thead>
						<tr>
							<td colspan="2">Firmware update</td>
						</tr>
					</thead>
					<tr>
						<th>Installed</th>
						<td>
							<span><% nvram_get("firmver"); %>.<% nvram_get("buildno"); %>_<% nvram_get("extendno"); %></span>
						</td>
					</tr>
					<tr>
						<th>Status</th>
						<td>
							<span id="xd6_upd_last"><% nvram_get("xd6_upd_last"); %></span>
							<input type="button" class="button_gen" style="margin-left:10px;" onclick="applyRule('start_xd6updcheck');" value="Check">
							<input type="button" class="button_gen" style="margin-left:10px;" onclick="installFirmware();" value="Download and install">
							<br><span>The image comes from this firmware's GitHub releases and is checked against the SHA256 sum published with it.</span>
						</td>
					</tr>
				</table>
				<div class="apply_gen">
					<input name="button" type="button" class="button_gen" onclick="applyRule('');" value="<#CTL_apply#>"/>
				</div>
			</td></tr>
	        </tbody>
            </table>
            </td>
       </tr>
      </table>
    </td>
    <td width="10" align="center" valign="top">&nbsp;</td>
  </tr>
</table>
<div id="footer"></div>
</form>

</body>
</html>
