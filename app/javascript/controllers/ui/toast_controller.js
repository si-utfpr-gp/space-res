import { Controller } from "@hotwired/stimulus";

import Toastify from "toastify";

export default class extends Controller {

    static values = {
        messageType: String,
        messageText: String,
        closeLabel: String
    };

    static bgMap = {
        notice: "linear-gradient(to right, #60a5fa, #3b82f6)",  // deeper blue to blue-600
        alert: "linear-gradient(to right, #f87171, #ef4444)",   // red-400 to red-600
        success: "linear-gradient(to right, #34d399, #22c55e)", // green-400 to green-600
        warning: "linear-gradient(to right, #facc15, #f59e0b)"  // amber-400 to amber-600
    };

    connect() {
        this.show();
    }

    show = () => {
        const text = this.messageTextValue;

        const type = this.messageTypeValue;
        const bgColor = this.constructor.bgMap[type];

        const toast = Toastify({
            text,
            duration: "3000",
            gravity: "top",
            position: "right",
            offset: { y: 72 }, // the height of the header, to leave the user menu free
            close: true,
            className: "flash-success",
            style: {
                background: bgColor,
                borderRadius: "8px",
                padding: "4px 4px 4px 20px",
                display: "flex",
                alignItems: "center",
                justifyContent: "space-between",
                gap: "8px",
                maxWidth: "min(24rem, calc(100% - 30px))"
            }
        }).showToast();

        // Toastify names its button in English and draws it too small and faint to touch.
        const button = toast.toastElement.querySelector(".toast-close");
        button.setAttribute("aria-label", this.closeLabelValue);
        Object.assign(button.style, { minWidth: "44px", minHeight: "44px", opacity: "1" });
    };
}
