const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

// Sync water_kitchen sensor
exports.syncWaterKitchen = functions.database
    .ref("/sensors/water_kitchen/detected")
    .onWrite(async (change) => {
        const detected = change.after.val();
        const timestamp = change.after.child("last_updated").val() || Date.now();

        await db.collection("sensors").doc("water_kitchen").set(
            {
                status: detected ? "WET" : "SAFE",
                detected,
                last_updated: new Date(timestamp * 1000),
                value: detected ? 1 : 0,
            },
            { merge: true },
        );

        console.log("Synced water_kitchen:", detected);
    });

// Sync water_bathroom sensor
exports.syncWaterBathroom = functions.database
    .ref("/sensors/water_bathroom/detected")
    .onWrite(async (change) => {
        const detected = change.after.val();
        const timestamp = change.after.child("last_updated").val() || Date.now();

        await db.collection("sensors").doc("water_bathroom").set(
            {
                status: detected ? "WET" : "SAFE",
                detected,
                last_updated: new Date(timestamp * 1000),
                value: detected ? 1 : 0,
            },
            { merge: true },
        );

        console.log("Synced water_bathroom:", detected);
    });

// Sync gas sensor
exports.syncGas = functions.database
    .ref("/sensors/gas")
    .onWrite(async (change) => {
        const gasData = change.after.val();

        await db.collection("sensors").doc("gas").set(
            {
                status: gasData.detected ? "ALERT" : "SAFE",
                detected: gasData.detected,
                value: gasData.value || 0,
                last_updated: new Date((gasData.last_updated * 1000) || Date.now()),
            },
            { merge: true },
        );

        console.log("Synced gas:", gasData.detected);
    });

// Sync motion sensor
exports.syncMotionBedroom = functions.database
    .ref("/sensors/motion_bedroom/detected")
    .onWrite(async (change) => {
        const detected = change.after.val();
        const timestamp = change.after.child("last_updated").val() || Date.now();

        await db.collection("sensors").doc("motion_bedroom").set(
            {
                status: detected ? 1 : 0,
                detected,
                last_updated: new Date(timestamp * 1000),
            },
            { merge: true },
        );

        console.log("Synced motion_bedroom:", detected);
    });
