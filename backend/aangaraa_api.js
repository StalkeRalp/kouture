const axios = require('axios');

/**
 * Aangaraa Pay API Integration Module
 * Handles the communication with Aangaraa Pay Gateway
 */
class AangaraaAPI {
    constructor(config) {
        this.baseUrl = config.baseUrl || 'https://aangaraa-pay.com/api/v1';
        this.apiKey = config.apiKey;
        this.idUniversite = config.idUniversite; // Using the context from docs
    }

    /**
     * Initiates a payment transaction
     * @param {Object} paymentData 
     * @returns {Promise<Object>} The API response with payUrl
     */
    async initierPaiement(paymentData) {
        try {
            // Mapping for the specific API structure provided in docs
            const payload = {
                id_student: paymentData.userId,
                id_tranche: paymentData.orderId, // Mapping order to tranche for this specific logic
                id_universite: this.idUniversite,
                amount: paymentData.amount,
                moyen_paiement: paymentData.method || 'MOMO',
            };

            const response = await axios.post(`${this.baseUrl}/payments/initiate`, payload, {
                headers: {
                    'Authorization': `Bearer ${this.apiKey}`,
                    'Content-Type': 'application/json'
                }
            });

            return response.data;
        } catch (error) {
            console.error('Aangaraa API Error:', error.response ? error.response.data : error.message);
            throw new Error('Erreur lors de l\'initiation du paiement');
        }
    }
}

module.exports = AangaraaAPI;
