public with sharing class IntegrationLogService {

    public static final String STATUS_SUCCESS = 'Success';
    public static final String STATUS_ERROR = 'Error';
    private static final Integer MAX_TEXT_LENGTH = 32768;

    /**
     * Writes a single log entry. Use this for all integration logging in the project.
     */
    public static void log(String source, String status, String message, Id orderId) {
        insert build(source, status, message, orderId, null);
    }

    public static Integration_Log__c build(
        String source, String status, String message, Id orderId, String payload
    ) {
        return new Integration_Log__c(
            Source__c = source,
            Status__c = status,
            Message__c = message == null ? null : message.abbreviate(MAX_TEXT_LENGTH),
            Payload__c = payload == null ? null : payload.abbreviate(MAX_TEXT_LENGTH),
            Order__c = orderId
        );
    }

    public static void logAll(List<Integration_Log__c> logs) {
        if (logs != null && !logs.isEmpty()) {
            insert logs;
        }
    }
}
