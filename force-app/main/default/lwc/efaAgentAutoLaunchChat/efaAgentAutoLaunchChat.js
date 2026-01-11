import { LightningElement, api } from 'lwc';

export default class EfaAgentAutoLaunchChat extends LightningElement {
    @api timeout = 5; // Timeout parameter (default is 5 seconds)
    @api orgId; // Org ID parameter
    @api deploymentName; // Deployment Name parameter
    @api baseUrl; // Base URL parameter
    @api scrt2Url; // scrt2 URL parameter
    @api language = 'en_US'; // Language parameter with a default value

    renderedCallback() {
        // Ensure the script is loaded only once
        if (!this.loaded) {
            console.log('Starting renderedCallback, loading script...');
            this.loaded = true;

            // Insert the script for initializing Embedded Messaging
            const script = document.createElement('script');
            script.src = `${this.baseUrl}/assets/js/bootstrap.min.js`;

            script.onload = () => {
                console.log('Script loaded, initializing Embedded Messaging...');
                this.initEmbeddedMessaging();
            };

            script.onerror = () => {
                console.error('Error loading the script.');
            };

            this.template.appendChild(script);
            console.log('Script appended to DOM.');
        }
    }

    initEmbeddedMessaging() {
        try {
            console.log('Initializing Embedded Messaging...');
            embeddedservice_bootstrap.settings.language = this.language;
            console.log('Language set to:', this.language);

            embeddedservice_bootstrap.init(
                this.orgId, // Org ID
                this.deploymentName,  // Deployment Name
                this.baseUrl,  // Base URL
                {
                    scrt2URL: this.scrt2Url  // scrt2 URL
                }
            );

            console.log('Embedded Messaging initialized successfully.');

            // Automatically launch the chat after timeout
            this.launchChatAutomatically();

        } catch (err) {
            console.error('Error loading Embedded Messaging:', err);
        }
    }

    // Method to automatically launch the chat window after the timeout
    launchChatAutomatically() {
        setTimeout(() => {
            if (typeof embeddedservice_bootstrap !== 'undefined' && embeddedservice_bootstrap.utilAPI) {
                console.log('Attempting to launch chat directly after timeout.');
                embeddedservice_bootstrap.utilAPI.launchChat()
                    .then(() => {
                        console.log('Chat launched automatically.');
                    })
                    .catch((error) => {
                        console.error('Error launching chat:', error);
                    });
            } else {
                console.error('embeddedservice_bootstrap or launchChat is undefined.');
            }
        }, this.timeout * 1000); // Convert timeout to milliseconds
    }
		
		// Method to manually trigger chat from button click
    handleLaunchChat() {
        console.log('Manual chat launch triggered.');
        embeddedservice_bootstrap.utilAPI.launchChat()
            .then(() => {
                console.log('Chat launched successfully from button.');
            })
            .catch((error) => {
                console.error('Error launching chat from button:', error);
            });
    }
}