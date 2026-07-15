<?php
/**
 * Xendit Payment Gateway Helper Class
 * 
 * This class provides integration with Xendit Invoice API
 * for payment processing in sandbox/production mode.
 */
class Xendit {
    // Sandbox API key - Replace with your actual Xendit API key
    private static $api_key = 'xnd_development_2XyvUPKe0bmmFOxO2wovtRg9TI9nDWmpQ0XahfrFO8GgURoffUH05wlu25G71B';
    
    // Webhook verification token - Get from Xendit Dashboard
    private static $webhook_token = 'wYZa9r01HsyXr6Dj9tUWawFmOcffVFOjb4gWNppqQzRGGH0F';
    
    // Set to true for production mode
    private static $is_production = false;
    
    // API URLs
    private static $sandbox_url = 'https://api.xendit.co';
    private static $production_url = 'https://api.xendit.co';
    
    /**
     * Get base URL based on environment
     */
    private static function getBaseUrl() {
        return self::$is_production ? self::$production_url : self::$sandbox_url;
    }
    
    /**
     * Set API key (for dynamic configuration)
     */
    public static function setApiKey($key) {
        self::$api_key = $key;
    }
    
    /**
     * Set webhook token
     */
    public static function setWebhookToken($token) {
        self::$webhook_token = $token;
    }
    
    /**
     * Get webhook token for verification
     */
    public static function getWebhookToken() {
        return self::$webhook_token;
    }
    
    /**
     * Make API request to Xendit
     * 
     * @param string $endpoint API endpoint
     * @param string $method HTTP method (GET, POST)
     * @param array $data Request data
     * @return array Response data
     */
    private static function request($endpoint, $method = 'GET', $data = null) {
        $url = self::getBaseUrl() . $endpoint;
        
        $ch = curl_init();
        curl_setopt($ch, CURLOPT_URL, $url);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_HTTPHEADER, [
            'Content-Type: application/json',
            'Authorization: Basic ' . base64_encode(self::$api_key . ':')
        ]);
        
        if ($method === 'POST') {
            curl_setopt($ch, CURLOPT_POST, true);
            if ($data) {
                curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($data));
            }
        }
        
        $response = curl_exec($ch);
        $http_code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $curl_error = curl_error($ch);
        curl_close($ch);
        
        if ($curl_error) {
            return [
                'success' => false,
                'error' => $curl_error,
                'http_code' => 0
            ];
        }
        
        $result = json_decode($response, true);
        
        return [
            'success' => $http_code >= 200 && $http_code < 300,
            'http_code' => $http_code,
            'data' => $result
        ];
    }
    
    /**
     * Create an invoice for payment
     * 
     * @param string $external_id Unique order ID
     * @param int $amount Amount in IDR
     * @param string $payer_email Customer email
     * @param string $description Invoice description
     * @param array $items Item details (optional)
     * @param array $customer Customer details (optional)
     * @return array Invoice response
     */
    public static function createInvoice($external_id, $amount, $payer_email, $description, $items = [], $customer = []) {
        $payload = [
            'external_id' => $external_id,
            'amount' => $amount,
            'payer_email' => $payer_email,
            'description' => $description,
            'invoice_duration' => 86400, // 24 hours
            'currency' => 'IDR',
            'success_redirect_url' => 'http://10.20.31.85/shoplino/payment_success.php?order_id=' . $external_id,
            'failure_redirect_url' => 'http://10.20.31.85/shoplino/payment_failed.php?order_id=' . $external_id
        ];
        
        // Add items if provided
        if (!empty($items)) {
            $payload['items'] = $items;
        }
        
        // Add customer details if provided
        if (!empty($customer)) {
            $payload['customer'] = $customer;
        }
        
        return self::request('/v2/invoices', 'POST', $payload);
    }
    
    /**
     * Get invoice by ID
     * 
     * @param string $invoice_id Xendit invoice ID
     * @return array Invoice data
     */
    public static function getInvoice($invoice_id) {
        return self::request('/v2/invoices/' . $invoice_id, 'GET');
    }
    
    /**
     * Get invoice by external ID
     * 
     * @param string $external_id Your order ID
     * @return array Invoice data
     */
    public static function getInvoiceByExternalId($external_id) {
        return self::request('/v2/invoices?external_id=' . urlencode($external_id), 'GET');
    }
    
    /**
     * Expire/cancel an invoice
     * 
     * @param string $invoice_id Xendit invoice ID
     * @return array Response
     */
    public static function expireInvoice($invoice_id) {
        return self::request('/invoices/' . $invoice_id . '/expire!', 'POST');
    }
    
    /**
     * Verify webhook callback token
     * 
     * @param string $token Token from webhook header
     * @return bool Is valid
     */
    public static function verifyWebhookToken($token) {
        return $token === self::$webhook_token;
    }
}
?>
