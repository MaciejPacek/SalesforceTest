// =====================================================================
// org-stats.apex  -  read-only (no DML). Prints org statistics for the
// "Org stats (data / metadata)" field of the Test Info sheet.
//
// Run:   sf apex run --file scripts/apex/org-stats.apex --target-org <alias>
//        (or Developer Console > Debug > Open Execute Anonymous Apex)
// Read:  look for lines starting with ORG_STATS (Developer Console: filter "ORG_STATS")
//
// DATA     = record count of standard business objects + all custom objects (SOQL COUNT()).
// METADATA = Apex, pages, flows, static resources, permission sets (SOQL)
//            + objects, fields, LWC, Aura, validation rules, flexipages, layouts
//            (Tooling API call to the same org; if it is not allowed, a describe fallback is used).
// Managed-package components are excluded where the API allows it.
// =====================================================================

String P = 'ORG_STATS | ';
Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();

// ---------------------------------------------------------------- DATA
List<String> stdNames = new List<String>{
    'Account','Contact','Lead','Opportunity','OpportunityLineItem','Case','Task','Event',
    'Campaign','CampaignMember','Contract','Order','OrderItem','Product2','Pricebook2',
    'PricebookEntry','Quote','QuoteLineItem','Asset','User','ContentDocument','Attachment','Note'
};
List<String> dataTargets = new List<String>();
for (String n : stdNames) {
    if (gd.containsKey(n.toLowerCase())) { dataTargets.add(n); }
}
List<String> customObjects = new List<String>();
for (String key : gd.keySet()) {
    if (!key.endsWith('__c')) { continue; }
    if (key.indexOf('__') != key.lastIndexOf('__')) { continue; } // managed package object (ns__Name__c)
    Schema.DescribeSObjectResult d = gd.get(key).getDescribe();
    if (d.isCustom() && !d.isCustomSetting() && d.isQueryable()) { customObjects.add(d.getName()); }
}
customObjects.sort();

Integer stdRecords = 0;
Integer customRecords = 0;
Integer skipped = 0;
List<String> lines = new List<String>();
for (String n : dataTargets) {
    if (Limits.getQueries() >= 95) { skipped++; continue; }
    try {
        Integer c = Database.countQuery('SELECT COUNT() FROM ' + n);
        stdRecords += c;
        if (c > 0) { lines.add(P + 'standard  ' + n + ' = ' + c); }
    } catch (Exception e) { lines.add(P + 'standard  ' + n + ' = n/a (' + e.getMessage() + ')'); }
}
for (String n : customObjects) {
    if (Limits.getQueries() >= 95) { skipped++; continue; }
    try {
        Integer c = Database.countQuery('SELECT COUNT() FROM ' + n);
        customRecords += c;
        lines.add(P + 'custom    ' + n + ' = ' + c);
    } catch (Exception e) { lines.add(P + 'custom    ' + n + ' = n/a (' + e.getMessage() + ')'); }
}
Integer totalRecords = stdRecords + customRecords;

// ------------------------------------------------------------ METADATA (SOQL)
Map<String, String> soqlMeta = new Map<String, String>{
    'ApexClass'         => 'SELECT COUNT() FROM ApexClass WHERE NamespacePrefix = null',
    'ApexTrigger'       => 'SELECT COUNT() FROM ApexTrigger WHERE NamespacePrefix = null',
    'ApexPage'          => 'SELECT COUNT() FROM ApexPage WHERE NamespacePrefix = null',
    'ApexComponent'     => 'SELECT COUNT() FROM ApexComponent WHERE NamespacePrefix = null',
    'StaticResource'    => 'SELECT COUNT() FROM StaticResource WHERE NamespacePrefix = null',
    'PermissionSet'     => 'SELECT COUNT() FROM PermissionSet WHERE IsOwnedByProfile = false AND NamespacePrefix = null',
    'Flow'              => 'SELECT COUNT() FROM FlowDefinitionView WHERE NamespacePrefix = null'
};
Map<String, Integer> meta = new Map<String, Integer>();
for (String k : new List<String>(soqlMeta.keySet())) {
    try { meta.put(k, Database.countQuery(soqlMeta.get(k))); }
    catch (Exception e) { meta.put(k, null); lines.add(P + 'metadata ' + k + ' = n/a (' + e.getMessage() + ')'); }
}

// ------------------------------------------------- METADATA (Tooling API, same org)
Map<String, String> toolingMeta = new Map<String, String>{
    'CustomObject'          => 'CustomObject',
    'CustomField'           => 'CustomField',
    'LightningComponentBundle' => 'LightningComponentBundle',
    'AuraDefinitionBundle'  => 'AuraDefinitionBundle',
    'ValidationRule'        => 'ValidationRule',
    'FlexiPage'             => 'FlexiPage',
    'Layout'                => 'Layout'
};
Boolean toolingOk = false;
String base = URL.getOrgDomainUrl().toExternalForm() + '/services/data/v60.0/tooling/query/?q=';
for (String k : new List<String>(toolingMeta.keySet())) {
    Integer found = null;
    for (String filter : new List<String>{ ' WHERE NamespacePrefix = null', '' }) {
        if (found != null) { break; }
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(base + EncodingUtil.urlEncode('SELECT COUNT() FROM ' + toolingMeta.get(k) + filter, 'UTF-8'));
            req.setMethod('GET');
            req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
            req.setTimeout(60000);
            HttpResponse res = new Http().send(req);
            if (res.getStatusCode() == 200) {
                Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                found = Integer.valueOf(body.get('totalSize'));
                toolingOk = true;
                if (filter == '') { lines.add(P + 'metadata ' + k + ' counted incl. managed packages (no namespace filter)'); }
            }
        } catch (Exception e) { /* try next variant */ }
    }
    meta.put(k, found);
}
if (!toolingOk) {
    // Fallback: custom objects and custom fields on the custom objects (describe only, no callout)
    Integer cf = 0;
    for (String n : customObjects) {
        for (Schema.SObjectField f : gd.get(n.toLowerCase()).getDescribe().fields.getMap().values()) {
            if (f.getDescribe().isCustom()) { cf++; }
        }
    }
    meta.put('CustomObject', customObjects.size());
    meta.put('CustomField', cf);
    lines.add(P + 'Tooling API not reachable from Apex: LWC, Aura, validation rules, flexipages, layouts NOT counted '
        + '(count them with sf CLI: sf data query --use-tooling-api), custom fields counted only on custom objects.');
}

Integer totalMeta = 0;
List<String> metaKeys = new List<String>(meta.keySet());
metaKeys.sort();
for (String k : metaKeys) {
    Integer v = meta.get(k);
    if (v != null) { totalMeta += v; }
}

// ---------------------------------------------------------------- OUTPUT
System.debug(P + '================ ORG STATS ================');
System.debug(P + 'Org Id: ' + UserInfo.getOrganizationId().left(15) + '  (do NOT put the Org Id or URL into the report)');
System.debug(P + '--- DATA ---');
for (String l : lines) { System.debug(l); }
System.debug(P + 'Standard objects records : ' + stdRecords);
System.debug(P + 'Custom objects          : ' + customObjects.size() + ' (records: ' + customRecords + ')');
System.debug(P + 'TOTAL RECORDS            : ' + totalRecords + (skipped > 0 ? '  (' + skipped + ' objects skipped, SOQL limit)' : ''));
System.debug(P + '--- METADATA ---');
for (String k : metaKeys) { System.debug(P + k + ' = ' + (meta.get(k) == null ? 'n/a' : String.valueOf(meta.get(k)))); }
System.debug(P + 'TOTAL METADATA COMPONENTS: ' + totalMeta);

Integer recRounded = totalRecords < 1000 ? Integer.valueOf(Math.round(totalRecords / 10.0) * 10) : Integer.valueOf(Math.round(totalRecords / 100.0) * 100);
Integer metaRounded = totalMeta < 1000 ? Integer.valueOf(Math.round(totalMeta / 10.0) * 10) : Integer.valueOf(Math.round(totalMeta / 100.0) * 100);
System.debug(P + '--- PASTE INTO "Org stats (data / metadata)" ---');
System.debug(P + '~' + recRounded + ' records and ~' + metaRounded + ' metadata components');
