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
<title><#Web_Title#> - XD6 Extras</title>
<link rel="stylesheet" type="text/css" href="index_style.css">
<link rel="stylesheet" type="text/css" href="form_style.css">
<script language="JavaScript" type="text/javascript" src="/js/jquery.js"></script>
<script language="JavaScript" type="text/javascript" src="/state.js"></script>
<script language="JavaScript" type="text/javascript" src="/general.js"></script>
<script language="JavaScript" type="text/javascript" src="/validator.js"></script>
<script language="JavaScript" type="text/javascript" src="/popup.js"></script>
<script language="JavaScript" type="text/javascript" src="/help.js"></script>
<script>
/* Settings for /usr/sbin/xd6-extras: notifications and scheduled backup. */

var xd6_events = ["boot", "newdev", "wan", "fw", "temp", "wg", "ts"];

function initial() {
	show_menu();

	var enabled = " " + document.form.xd6_ntf_events.value + " ";
	for (var i = 0; i < xd6_events.length; i++)
		document.getElementById("ev_" + xd6_events[i]).checked =
			(enabled.indexOf(" " + xd6_events[i] + " ") != -1);

	var hours = document.form.xd6_bak_hour;
	for (var h = 0; h < 24; h++)
		hours.options[h] = new Option((h < 10 ? "0" : "") + h + ":15", h);

	document.form.xd6_bak_enable.value = "<% nvram_get("xd6_bak_enable"); %>";
	hours.value = "<% nvram_get("xd6_bak_hour"); %>";
}

function collect() {
	var list = [];
	for (var i = 0; i < xd6_events.length; i++)
		if (document.getElementById("ev_" + xd6_events[i]).checked)
			list.push(xd6_events[i]);
	document.form.xd6_ntf_events.value = list.join(" ");

	if (!validator.numberRange(document.form.xd6_ntf_temp, 50, 120) ||
	    !validator.numberRange(document.form.xd6_bak_keep, 1, 365))
		return false;

	var url = document.form.xd6_bak_url.value;
	if (document.form.xd6_bak_enable.value != "0" &&
	    !/^(smb|nfs|ftp|ftps|http|https):\/\/[^\/]+/.test(url)) {
		alert("Backup target must start with smb://, nfs://, ftp://, ftps://, http:// or https://");
		document.form.xd6_bak_url.focus();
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
</script>
</head>

<body onload="initial();" onunLoad="return unload_body();" class="bg">
<div id="TopBanner"></div>
<div id="Loading" class="popup_bg"></div>

<iframe name="hidden_frame" id="hidden_frame" src="" width="0" height="0" frameborder="0"></iframe>
<form method="post" name="form" id="ruleForm" action="/start_apply.htm" target="hidden_frame">
<input type="hidden" name="current_page" value="Tools_XD6.asp">
<input type="hidden" name="next_page" value="Tools_XD6.asp">
<input type="hidden" name="modified" value="0">
<input type="hidden" name="action_mode" value="apply">
<input type="hidden" name="action_script" value="restart_xd6apply">
<input type="hidden" name="action_wait" value="5">
<input type="hidden" name="first_time" value="">
<input type="hidden" name="SystemCmd" value="">
<input type="hidden" name="preferred_lang" id="preferred_lang" value="<% nvram_get("preferred_lang"); %>">
<input type="hidden" name="firmver" value="<% nvram_get("firmver"); %>">
<input type="hidden" name="xd6_ntf_events" value="<% nvram_get("xd6_ntf_events"); %>">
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
			<div class="formfonttitle"><#menu5_6#> - XD6 Extras</div>
			<div style="margin:10px 0 10px 5px;" class="splitLine"></div>
			<div class="formfontdesc">Notifications and scheduled backups built into this XD6 firmware. Tokens and passwords are stored in nvram as plain text, like the Wi-Fi keys.</div>

				<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:8px;">
					<thead>
						<tr>
							<td colspan="2">Notifications</td>
						</tr>
					</thead>
					<tr>
						<th>Enable notifications</th>
						<td>
							<input type="radio" name="xd6_ntf_enable" class="input" value="1" <% nvram_match_x("", "xd6_ntf_enable", "1", "checked"); %>><#checkbox_Yes#>
							<input type="radio" name="xd6_ntf_enable" class="input" value="0" <% nvram_match_x("", "xd6_ntf_enable", "0", "checked"); %>><#checkbox_No#>
						</td>
					</tr>
					<tr>
						<th>Events</th>
						<td>
							<input type="checkbox" id="ev_boot"><label for="ev_boot">Router started</label><br>
							<input type="checkbox" id="ev_newdev"><label for="ev_newdev">New device on the network</label><br>
							<input type="checkbox" id="ev_wan"><label for="ev_wan">Internet outage (reported when it is back)</label><br>
							<input type="checkbox" id="ev_fw"><label for="ev_fw">Firmware update available</label><br>
							<input type="checkbox" id="ev_temp"><label for="ev_temp">High CPU temperature</label><br>
							<input type="checkbox" id="ev_wg"><label for="ev_wg">WireGuard server: client connected</label><br>
							<input type="checkbox" id="ev_ts"><label for="ev_ts">Tailscale: new device in the tailnet, device connected</label>
						</td>
					</tr>
					<tr>
						<th>CPU temperature limit</th>
						<td>
							<input type="text" maxlength="3" class="input_6_table" name="xd6_ntf_temp" onKeyPress="return validator.isNumber(this,event);" value="<% nvram_get("xd6_ntf_temp"); %>" autocorrect="off" autocapitalize="off"> &deg;C
							<span>Default: 95</span>
						</td>
					</tr>
					<tr>
						<th>Telegram bot token</th>
						<td>
							<input type="password" maxlength="128" class="input_32_table" name="xd6_ntf_tg_token" value="<% nvram_get("xd6_ntf_tg_token"); %>" autocomplete="new-password" autocorrect="off" autocapitalize="off">
						</td>
					</tr>
					<tr>
						<th>Telegram chat ID</th>
						<td>
							<input type="text" maxlength="32" class="input_20_table" name="xd6_ntf_tg_chat" value="<% nvram_get("xd6_ntf_tg_chat"); %>" autocorrect="off" autocapitalize="off">
						</td>
					</tr>
					<tr>
						<th>ntfy topic URL</th>
						<td>
							<input type="text" maxlength="255" class="input_32_table" name="xd6_ntf_ntfy_url" value="<% nvram_get("xd6_ntf_ntfy_url"); %>" placeholder="https://ntfy.sh/my-secret-topic" autocorrect="off" autocapitalize="off">
						</td>
					</tr>
					<tr>
						<th>ntfy access token (optional)</th>
						<td>
							<input type="password" maxlength="128" class="input_32_table" name="xd6_ntf_ntfy_token" value="<% nvram_get("xd6_ntf_ntfy_token"); %>" autocomplete="new-password" autocorrect="off" autocapitalize="off">
						</td>
					</tr>
					<tr>
						<th>Webhook URL (JSON POST, e.g. Home Assistant)</th>
						<td>
							<input type="text" maxlength="255" class="input_32_table" name="xd6_ntf_hook_url" value="<% nvram_get("xd6_ntf_hook_url"); %>" placeholder="http://192.168.1.2:8123/api/webhook/..." autocorrect="off" autocapitalize="off">
						</td>
					</tr>
					<tr>
						<th>Last test</th>
						<td>
							<span><% nvram_get("xd6_ntf_last"); %></span>
							<input type="button" class="button_gen" style="margin-left:10px;" onclick="applyRule('start_xd6test');" value="Save and test">
						</td>
					</tr>
				</table>

				<table width="100%" border="1" align="center" cellpadding="4" cellspacing="0" bordercolor="#6b8fa3" class="FormTable" style="margin-top:8px;">
					<thead>
						<tr>
							<td colspan="2">Backup of settings and /jffs</td>
						</tr>
					</thead>
					<tr>
						<th>Schedule</th>
						<td>
							<select name="xd6_bak_enable" class="input_option">
								<option value="0">Off</option>
								<option value="1">Every day</option>
								<option value="2">Every Sunday</option>
							</select>
							at
							<select name="xd6_bak_hour" class="input_option"></select>
						</td>
					</tr>
					<tr>
						<th>Target</th>
						<td>
							<input type="text" maxlength="255" class="input_32_table" name="xd6_bak_url" value="<% nvram_get("xd6_bak_url"); %>" placeholder="smb://192.168.1.2/backup/router" autocorrect="off" autocapitalize="off">
							<br><span>smb://host/share/dir, nfs://host/export/dir, ftp(s)://host/dir or http(s)://host/dir (WebDAV)</span>
						</td>
					</tr>
					<tr>
						<th>User name</th>
						<td>
							<input type="text" maxlength="64" class="input_20_table" name="xd6_bak_user" value="<% nvram_get("xd6_bak_user"); %>" autocorrect="off" autocapitalize="off">
						</td>
					</tr>
					<tr>
						<th>Password</th>
						<td>
							<input type="password" maxlength="128" class="input_20_table" name="xd6_bak_pass" value="<% nvram_get("xd6_bak_pass"); %>" autocomplete="new-password" autocorrect="off" autocapitalize="off">
							<span>No commas for smb:// targets</span>
						</td>
					</tr>
					<tr>
						<th>Encrypt archive with password (optional)</th>
						<td>
							<input type="password" maxlength="128" class="input_20_table" name="xd6_bak_key" value="<% nvram_get("xd6_bak_key"); %>" autocomplete="new-password" autocorrect="off" autocapitalize="off">
							<br><span>Restore with: openssl enc -d -aes-256-cbc -pbkdf2 -in FILE.tar.enc -out FILE.tar</span>
						</td>
					</tr>
					<tr>
						<th>Include /jffs (scripts, addons, certificates)</th>
						<td>
							<input type="radio" name="xd6_bak_jffs" class="input" value="1" <% nvram_match_x("", "xd6_bak_jffs", "1", "checked"); %>><#checkbox_Yes#>
							<input type="radio" name="xd6_bak_jffs" class="input" value="0" <% nvram_match_x("", "xd6_bak_jffs", "0", "checked"); %>><#checkbox_No#>
						</td>
					</tr>
					<tr>
						<th>Archives to keep (smb and nfs targets)</th>
						<td>
							<input type="text" maxlength="3" class="input_6_table" name="xd6_bak_keep" onKeyPress="return validator.isNumber(this,event);" value="<% nvram_get("xd6_bak_keep"); %>" autocorrect="off" autocapitalize="off">
							<span>Default: 14</span>
						</td>
					</tr>
					<tr>
						<th>Last backup</th>
						<td>
							<span><% nvram_get("xd6_bak_last"); %></span>
							<input type="button" class="button_gen" style="margin-left:10px;" onclick="applyRule('start_xd6backup');" value="Save and back up now">
						</td>
					</tr>
				</table>
				<div class="formfontdesc" style="margin-top:8px;">The archive contains Wi-Fi keys, VPN keys and the admin password hash. Keep the target private or set an encryption password.</div>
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
