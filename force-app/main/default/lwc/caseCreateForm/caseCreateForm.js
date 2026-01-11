import { LightningElement, api } from 'lwc';
import createCase from "@salesforce/apex/CreateCaseFormController.createCase";

export default class CreateCaseForm extends LightningElement {

    @api params = [];
    caseSubject = '';
    caseDescription = '';

    connectedCallback() {

        this.params.forEach( param => {

            if ( param.paramType && param.paramValue ) {

                this.caseDescription += 
                    "\n" + param.paramType + " : " 
                    + param.paramValue; 

            } 

        } );

    }

    handleCaseSubjectChange( event ) {

        this.caseSubject = event.target.value;

    }

    handleCaseDescriptionChange( event ) {

        this.caseDescription = event.target.value;

    }

    createCaseRecord() {

        createCase( {
            subject: this.caseSubject,
            description: this.caseDescription
        } )
        .then( result => {

            console.log( 'Case created successfully: ', result );

            this.showCaseForm = false;

            this.dispatchEvent( new CustomEvent(
                'casecomplete', 
                { detail: { message: 'Case created successfully!!!' } }
            ) );

        } )
        .catch( error => {
            console.error( 'Error creating case: ', error );
            this.dispatchEvent( new CustomEvent(
                'casecomplete', 
                { detail: { message: 'Error creating case!!!' } }
            ) );
        } )

    }

}