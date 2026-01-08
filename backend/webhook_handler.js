const admin = require('firebase-admin');

/**
 * Handles the webhook callback from Aangaraa Pay
 * @param {Object} payload The webhook body
 */
async function handleWebhook(payload) {
    const { payToken, status, message } = payload;

    console.log(`Processing webhook for token: ${payToken}, status: ${status}`);

    const db = admin.firestore();

    // 1. Find the order with this transaction ID
    const ordersRef = db.collection('orders');
    const snapshot = await ordersRef.where('transactionId', '==', payToken).limit(1).get();

    if (snapshot.empty) {
        console.error(`No order found for transaction identifier: ${payToken}`);
        throw new Error('Order not found');
    }

    const orderDoc = snapshot.docs[0];
    const orderData = orderDoc.data();

    // 2. Map status
    let internalStatus = 'pending';
    let orderUpdate = {};

    switch (status) {
        case 'SUCCESSFUL':
            internalStatus = 'success';
            orderUpdate = {
                'paymentStatus': 'success',
                'isAcomptePaid': true,
                'acompteAmount': orderData.price, // Or actual paid amount if different
                'status': 'confirmed', // Automatically confirm on payment
                'updatedAt': admin.firestore.FieldValue.serverTimestamp()
            };
            break;
        case 'FAILED':
            internalStatus = 'failed';
            orderUpdate = { 'paymentStatus': 'failed' };
            break;
        case 'EXPIRED':
            internalStatus = 'canceled';
            orderUpdate = { 'paymentStatus': 'canceled' };
            break;
        default:
            internalStatus = 'pending';
    }

    // 3. Update Order in Firestore
    await orderDoc.ref.update(orderUpdate);

    // 4. Add to Order Logs
    await orderDoc.ref.collection('logs').add({
        id: admin.database().ref().push().key, // simple way to get a unique id if not using UUID lib
        orderId: orderDoc.id,
        senderId: 'system',
        message: `Paiement ${status}: ${message || ''}`,
        timestamp: admin.firestore.Timestamp.now(),
        type: 'statusChange'
    });

    return { success: true, status: internalStatus };
}

module.exports = { handleWebhook };
