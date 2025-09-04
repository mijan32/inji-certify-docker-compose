CREATE DATABASE inji_certify
  ENCODING = 'UTF8'
  LC_COLLATE = 'en_US.UTF-8'
  LC_CTYPE = 'en_US.UTF-8'
  TABLESPACE = pg_default
  OWNER = postgres
  TEMPLATE  = template0;

COMMENT ON DATABASE inji_certify IS 'certify related data is stored in this database';

\c inji_certify postgres

DROP SCHEMA IF EXISTS certify CASCADE;
CREATE SCHEMA certify;
ALTER SCHEMA certify OWNER TO postgres;
ALTER DATABASE inji_certify SET search_path TO certify,pg_catalog,public;

--- keymanager specific DB changes ---
CREATE TABLE certify.key_alias(
                                  id character varying(36) NOT NULL,
                                  app_id character varying(36) NOT NULL,
                                  ref_id character varying(128),
                                  key_gen_dtimes timestamp,
                                  key_expire_dtimes timestamp,
                                  status_code character varying(36),
                                  lang_code character varying(3),
                                  cr_by character varying(256) NOT NULL,
                                  cr_dtimes timestamp NOT NULL,
                                  upd_by character varying(256),
                                  upd_dtimes timestamp,
                                  is_deleted boolean DEFAULT FALSE,
                                  del_dtimes timestamp,
                                  cert_thumbprint character varying(100),
                                  uni_ident character varying(50),
                                  CONSTRAINT pk_keymals_id PRIMARY KEY (id),
                                  CONSTRAINT uni_ident_const UNIQUE (uni_ident)
);

CREATE TABLE certify.key_policy_def(
                                       app_id character varying(36) NOT NULL,
                                       key_validity_duration smallint,
                                       is_active boolean NOT NULL,
                                       pre_expire_days smallint,
                                       access_allowed character varying(1024),
                                       cr_by character varying(256) NOT NULL,
                                       cr_dtimes timestamp NOT NULL,
                                       upd_by character varying(256),
                                       upd_dtimes timestamp,
                                       is_deleted boolean DEFAULT FALSE,
                                       del_dtimes timestamp,
                                       CONSTRAINT pk_keypdef_id PRIMARY KEY (app_id)
);

CREATE TABLE certify.key_store(
                                  id character varying(36) NOT NULL,
                                  master_key character varying(36) NOT NULL,
                                  private_key character varying(2500) NOT NULL,
                                  certificate_data character varying NOT NULL,
                                  cr_by character varying(256) NOT NULL,
                                  cr_dtimes timestamp NOT NULL,
                                  upd_by character varying(256),
                                  upd_dtimes timestamp,
                                  is_deleted boolean DEFAULT FALSE,
                                  del_dtimes timestamp,
                                  CONSTRAINT pk_keystr_id PRIMARY KEY (id)
);

CREATE TABLE certify.ca_cert_store(
    cert_id character varying(36) NOT NULL,
    cert_subject character varying(500) NOT NULL,
    cert_issuer character varying(500) NOT NULL,
    issuer_id character varying(36) NOT NULL,
    cert_not_before timestamp,
    cert_not_after timestamp,
    crl_uri character varying(120),
    cert_data character varying,
    cert_thumbprint character varying(100),
    cert_serial_no character varying(50),
    partner_domain character varying(36),
    cr_by character varying(256),
    cr_dtimes timestamp,
    upd_by character varying(256),
    upd_dtimes timestamp,
    is_deleted boolean DEFAULT FALSE,
    del_dtimes timestamp,
    ca_cert_type character varying(25),
    CONSTRAINT pk_cacs_id PRIMARY KEY (cert_id),
    CONSTRAINT cert_thumbprint_unique UNIQUE (cert_thumbprint,partner_domain)

);

CREATE TABLE certify.rendering_template (
                                    id varchar(128) NOT NULL,
                                    template VARCHAR NOT NULL,
                                    cr_dtimes timestamp NOT NULL,
                                    upd_dtimes timestamp,
                                    CONSTRAINT pk_svgtmp_id PRIMARY KEY (id)
);

CREATE TABLE certify.credential_template(
                                    context character varying(1024) NOT NULL,
                                    credential_type character varying(512) NOT NULL,
                                    template VARCHAR NOT NULL,
                                    cr_dtimes timestamp NOT NULL default now(),
                                    upd_dtimes timestamp,
                                    CONSTRAINT pk_template PRIMARY KEY (context, credential_type)
);

INSERT INTO certify.credential_template (context, credential_type, template, cr_dtimes, upd_dtimes) VALUES ('https://www.w3.org/2018/credentials/v1', 'FarmerCredential,VerifiableCredential', '{
     "@context": [
         "https://www.w3.org/2018/credentials/v1",
         "https://piyush7034.github.io/my-files/farmer.json",
         "https://w3id.org/security/suites/ed25519-2020/v1"
     ],
     "issuer": "${_issuer}",
     "type": [
         "VerifiableCredential",
         "FarmerCredential"
     ],
     "issuanceDate": "${validFrom}",
     "expirationDate": "${validUntil}",
     "credentialSubject": {
         "id": "${_holderId}",
         "fullName": "${fullName}",
         "mobileNumber": "${mobileNumber}",
         "dateOfBirth": "${dateOfBirth}",
         "gender": "${gender}",
         "state": "${state}",
         "district": "${district}",
         "villageOrTown": "${villageOrTown}",
         "postalCode": "${postalCode}",
         "landArea": "${landArea}",
         "landOwnershipType": "${landOwnershipType}",
         "primaryCropType": "${primaryCropType}",
         "secondaryCropType": "${secondaryCropType}",
         "face": "${face}",
         "farmerID": "${farmerID}"
     }
}
', '2024-10-24 12:32:38.065994', NULL);

INSERT INTO certify.credential_template (context, credential_type, template, cr_dtimes, upd_dtimes) VALUES ('https://www.w3.org/ns/credentials/v2', 'FarmerCredential,VerifiableCredential', '{
    "@context": [
        "https://www.w3.org/ns/credentials/v2",
        "https://piyush7034.github.io/my-files/farmer.json",
        "https://w3id.org/security/suites/ed25519-2020/v1"
    ],
    "issuer": "${_issuer}",
    "type": [
        "VerifiableCredential",
        "FarmerCredential"
    ],
    "validFrom": "${validFrom}",
    "validUntil": "${validUntil}",
    "credentialSubject": {
        "id": "${_holderId}",
        "fullName": "${fullName}",
        "mobileNumber": "${mobileNumber}",
        "dateOfBirth": "${dateOfBirth}",
        "gender": "${gender}",
        "state": "${state}",
        "district": "${district}",
        "villageOrTown": "${villageOrTown}",
        "postalCode": "${postalCode}",
        "landArea": "${landArea}",
        "landOwnershipType": "${landOwnershipType}",
        "primaryCropType": "${primaryCropType}",
        "secondaryCropType": "${secondaryCropType}",
        "face": "${face}",
        "farmerID": "${farmerID}"
    }
}', '2024-10-24 12:32:38.065994', NULL);

INSERT INTO certify.key_policy_def(APP_ID,KEY_VALIDITY_DURATION,PRE_EXPIRE_DAYS,ACCESS_ALLOWED,IS_ACTIVE,CR_BY,CR_DTIMES) VALUES('ROOT', 2920, 1125, 'NA', true, 'mosipadmin', now());
INSERT INTO certify.key_policy_def(APP_ID,KEY_VALIDITY_DURATION,PRE_EXPIRE_DAYS,ACCESS_ALLOWED,IS_ACTIVE,CR_BY,CR_DTIMES) VALUES('CERTIFY_SERVICE', 1095, 60, 'NA', true, 'mosipadmin', now());
INSERT INTO certify.key_policy_def(APP_ID,KEY_VALIDITY_DURATION,PRE_EXPIRE_DAYS,ACCESS_ALLOWED,IS_ACTIVE,CR_BY,CR_DTIMES) VALUES('CERTIFY_PARTNER', 1095, 60, 'NA', true, 'mosipadmin', now());
INSERT INTO certify.key_policy_def(APP_ID,KEY_VALIDITY_DURATION,PRE_EXPIRE_DAYS,ACCESS_ALLOWED,IS_ACTIVE,CR_BY,CR_DTIMES) VALUES('CERTIFY_VC_SIGN_RSA', 1095, 60, 'NA', true, 'mosipadmin', now());
INSERT INTO certify.key_policy_def(APP_ID,KEY_VALIDITY_DURATION,PRE_EXPIRE_DAYS,ACCESS_ALLOWED,IS_ACTIVE,CR_BY,CR_DTIMES) VALUES('CERTIFY_VC_SIGN_ED25519', 1095, 60, 'NA', true, 'mosipadmin', now());
INSERT INTO certify.key_policy_def(APP_ID,KEY_VALIDITY_DURATION,PRE_EXPIRE_DAYS,ACCESS_ALLOWED,IS_ACTIVE,CR_BY,CR_DTIMES) VALUES('BASE', 1095, 60, 'NA', true, 'mosipadmin', now());
CREATE TABLE certify.registration_receipt_data (
    registration_id VARCHAR(36) NOT NULL,
    car_registration_number VARCHAR(255),
    registration_date VARCHAR,
    rural_property_name VARCHAR(255),
    municipality VARCHAR(255),
    latitude VARCHAR(50),
    longitude VARCHAR(50),
    total_area NUMERIC(12,4),
    fiscal_modules NUMERIC(12,4),
    protocol_code VARCHAR(255),
    cpf VARCHAR(20),
    holder_name VARCHAR(255),
    total_area_declared NUMERIC(12,4),
    administrative_easement_area NUMERIC(12,4),
    net_area NUMERIC(12,4),
    consolidated_area NUMERIC(12,4),
    native_vegetation_remnant NUMERIC(12,4),
    legal_reserve_area NUMERIC(12,4),
    permanent_preservation_area NUMERIC(12,4),
    restricted_use_area NUMERIC(12,4),
	CONSTRAINT pk_reg_id_code PRIMARY KEY (registration_id)
);
CREATE TABLE certify.statement_data(
    statement_id VARCHAR(36) NOT NULL,
    car_registration_number VARCHAR(255),
    registration_date VARCHAR,
    date_of_last_amendment VARCHAR,
    rural_property_area NUMERIC(12,4),
    latitude VARCHAR(50),
    longitude VARCHAR(50),
    municipality VARCHAR(255),
    external_condition VARCHAR(255),
    registration_status VARCHAR(100),
    pra_condition VARCHAR(255),
    land_cover VARCHAR(255),
    native_vegetation_remnant_area NUMERIC(12,4),
    consolidated_rural_area NUMERIC(12,4),
    administrative_easement_area NUMERIC(12,4),
    location_of_legal_reserve VARCHAR(255),
    registered_legal_reserve_area NUMERIC(12,4),
    georeferenced_legal_reserve_area NUMERIC(12,4),
    approved_legal_reserve_area_not_registered NUMERIC(12,4),
    proposed_legal_reserve_area NUMERIC(12,4),
    total_legal_reserve_declared NUMERIC(12,4),
    permanent_preservation_areas_app NUMERIC(12,4),
    app_in_consolidated_rural_area NUMERIC(12,4),
    app_in_native_vegetation_remnant_area NUMERIC(12,4),
    restricted_use_areas NUMERIC(12,4),
    legal_reserve_deficit_excess NUMERIC(12,4),
    legal_reserve_area_to_recompose NUMERIC(12,4),
    permanent_preservation_areas_to_recompose NUMERIC(12,4),
    restricted_use_area_to_recompose NUMERIC(12,4),
    embargoed_area_description VARCHAR(255),
    embargoed_area_processing_date VARCHAR,
    embargoed_area_overlap NUMERIC(12,4),
    embargoed_area_overlap_percentage NUMERIC(7,4),
    conservation_unit_description VARCHAR(255),
    conservation_unit_processing_date VARCHAR,
    conservation_unit_overlap_area NUMERIC(12,4),
    conservation_unit_overlap_percentage NUMERIC(7,4),
	CONSTRAINT pk_stmt_id_code PRIMARY KEY (statement_id)
);



INSERT INTO certify.registration_receipt_data (
    registration_id,
    car_registration_number,
    registration_date,
    rural_property_name,
    municipality,
    latitude,
    longitude,
    total_area,
    fiscal_modules,
    protocol_code,
    cpf,
    holder_name,
    total_area_declared,
    administrative_easement_area,
    net_area,
    consolidated_area,
    native_vegetation_remnant,
    legal_reserve_area,
    permanent_preservation_area,
    restricted_use_area
)
VALUES
    ('2154189532',
     'GO-5220009-75F5.A618.6575.4003.BC3B.3901.93D4.E5C0',
     '2024-10-25T16:40:31Z',
     'Test Farm',
     'Saint John of Alliance, State: Goias',
     '13.25',
     '10.38',
     1167.1764,
     16.6739,
     'GO-5220009-6C3F.E6F7.FB51.C627.CC38.D58A.2A48.FCC8',
     '931.877.970-40',
     'Test name',
     1167.1764,
     67.8901, 3400.0, 2700.5, 650.4, 400.3, 250.2, 150.1),
    ('5614273165',
     'MT-3310008-B7H9.C142.9726.6225.DE5D.5123.15E6.G7H2',
     '2024-11-15T09:23:45Z',
     'Saint Helena Farm',
     'Sinop, State: Mato Grosso',
     '36.82',
     '22.15',
     2345.6789,
     33.4567,
     'MT-3310008-7D4E.F8H9.GC62.D738.DE49.E69B.3B59.GFD2',
     '654.321.987-60',
     'Maria Oliveira Santos',
     2345.6789,
     45.6789, 2300.0, 1800.5, 500.3, 300.2, 200.1, 100.0);









INSERT INTO certify.statement_data (
	statement_id,
    car_registration_number,
    registration_date,
    date_of_last_amendment,
    rural_property_area,
    latitude,
    longitude,
    municipality,
    external_condition,
    registration_status,
    pra_condition,
    land_cover,
    native_vegetation_remnant_area,
    consolidated_rural_area,
    administrative_easement_area,
    location_of_legal_reserve,
    registered_legal_reserve_area,
    georeferenced_legal_reserve_area,
    approved_legal_reserve_area_not_registered,
    proposed_legal_reserve_area,
    total_legal_reserve_declared,
    permanent_preservation_areas_app,
    app_in_consolidated_rural_area,
    app_in_native_vegetation_remnant_area,
    restricted_use_areas,
    legal_reserve_deficit_excess,
    legal_reserve_area_to_recompose,
    permanent_preservation_areas_to_recompose,
    restricted_use_area_to_recompose,
    embargoed_area_description,
    embargoed_area_processing_date,
    embargoed_area_overlap,
    embargoed_area_overlap_percentage,
    conservation_unit_description,
    conservation_unit_processing_date,
    conservation_unit_overlap_area,
    conservation_unit_overlap_percentage
)
VALUES
    ('2154189532','GO-5220010-85F6.B619.7576.5004.CD4C.4902.04D5.F6D1',
     '2024-10-26 14:30:45',
     '2024-10-26',
     892.5632,
     '14.36',
     '11.49',
     'Saint John of Alliance',
     'Under Review',
     'Pending',
     'Preliminary', 'Mixed Vegetation',
     145.6782, 612.3456, 50.2134,
     'Partially Mapped',
     105.4321, 98.7654, 12.3456,
     95.6543, 90.1234,
     55.4321, 30.2109, 25.6789,
     40.5678, -156.7890,
     25.4321, 18.7654, 12.3456,
     'Potential Environmental Impact',
     '2024-10-26',
     456.7890, 51.2345,
     'Environmental Protection Area - POUSO ALTO ENVIRONMENTAL PROTECTION AREA',
     '2024-10-26',
     892.5632, 100.0),
    ('5614273165','GO-5220011-95F7.C620.8577.6005.DE5D.5903.15E6.G7E2',
     '2024-10-27 09:15:22',
     '2024-10-27',
     1546.2981,
     '15.47',
     '12.60',
     'Guimaraes Plateau',
     'Completed',
     'Active',
     'Final', 'Forest',
     356.7890, 1024.5678, 78.9012,
     'Fully Mapped',
     245.6789, 230.1234, 25.6789,
     215.4321, 210.9876,
     98.7654, 65.4321, 55.6789,
     70.2345, -289.0123,
     45.6789, 35.4321, 25.6789,
     'No Active Restrictions',
     '2024-10-27',
     987.6543, 63.8901,
     'Guimaraes Plateau National Park',
     '2024-10-27',
     1546.2981, 100.0);
     INSERT INTO certify.credential_template (context, credential_type, template, cr_dtimes, upd_dtimes)
     VALUES (
         'https://www.w3.org/2018/credentials/v1',
         'RegistrationReceiptCredential,VerifiableCredential',
         '{
              "@context": [
                      "https://www.w3.org/2018/credentials/v1",
                      "https://mosip.github.io/inji-config/contexts/landregistry-registration-receipt-context.json",
                      "https://w3id.org/security/suites/ed25519-2020/v1"
              ],
              "issuer": "${_issuer}",
              "type": [
                  "VerifiableCredential",
                  "RegistrationReceiptCredential"
              ],
              "issuanceDate": "${validFrom}",
              "expirationDate": "${validUntil}",
              "credentialSubject": {
                 "NumberOfCAR": "${car_registration_number}",
                 "RegistrationDate": "${registration_date}",
                 "RuralPropertyName": "${rural_property_name}",
                 "Municipality": "${municipality}",
                 "Latitude": "${latitude}",
                 "Longitude": "${longitude}",
                 "TotalArea": ${total_area},
                 "FiscalModules": ${fiscal_modules},
                 "ProtocolCode": "${protocol_code}",
                 "CPF": "${cpf}",
                 "HolderName": "${holder_name}",
                 "TotalDeclaredArea": ${total_area_declared},
                 "AdministrativeEasementArea": ${administrative_easement_area},
                 "NetArea": ${net_area},
                 "ConsolidatedArea": ${consolidated_area},
                 "NativeVegetationRemnant": ${native_vegetation_remnant},
                 "LegalReserveArea": ${legal_reserve_area},
                 "PermanentPreservationArea": ${permanent_preservation_area},
                 "RestrictedUseArea": ${restricted_use_area}
              }
          }
     ', '2024-10-24 12:32:38.065994', NULL);

     INSERT INTO certify.credential_template (context, credential_type, template, cr_dtimes, upd_dtimes)
     VALUES (
         'https://www.w3.org/2018/credentials/v1',
         'LandStatementCredential,VerifiableCredential',
         '{
              "@context": [
                      "https://www.w3.org/2018/credentials/v1",
                      "https://mosip.github.io/inji-config/contexts/landregistry-statement-context.json",
                      "https://w3id.org/security/suites/ed25519-2020/v1"
              ],
              "issuer": "${_issuer}",
              "type": [
                  "VerifiableCredential",
                  "LandStatementCredential"
              ],
              "issuanceDate": "${validFrom}",
              "expirationDate": "${validUntil}",
              "credentialSubject": {
                 "NumberOfCAR": "${car_registration_number}",
                 "RegistrationDate": "${registration_date}",
                 "LastModificationDate": "${date_of_last_amendment}",
                 "RuralPropertyArea": ${rural_property_area},
                 "Latitude": "${latitude}",
                 "Longitude": "${longitude}",
                 "Municipality": "${municipality}",
                 "ExternalCondition": "${external_condition}",
                 "RegistrationStatus": "${registration_status}",
                 "PRACondition": "${pra_condition}",
                 "GroundCoverage": "${land_cover}",
                 "NativeVegetationRemnantArea": ${native_vegetation_remnant_area},
                 "ConsolidatedRuralArea": ${consolidated_rural_area},
                 "AdministrativeEasementArea": ${administrative_easement_area},
                 "LegalReserveLocation": "${location_of_legal_reserve}",
                 "RegisteredLegalReserveArea": ${registered_legal_reserve_area},
                 "GeoreferencedLegalReserveArea": ${georeferenced_legal_reserve_area},
                 "ApprovedUnregisteredLegalReserveArea": ${approved_legal_reserve_area_not_registered},
                 "ProposedLegalReserveArea": ${proposed_legal_reserve_area},
                 "TotalDeclaredLegalReserve": ${total_legal_reserve_declared},
                 "PermanentPreservationAreas": ${permanent_preservation_areas_app},
                 "APPInConsolidatedRuralArea": ${app_in_consolidated_rural_area},
                 "APPInNativeVegetationRemnantArea": ${app_in_native_vegetation_remnant_area},
                 "RestrictedUseAreas": ${restricted_use_areas},
                 "LegalReserveDeficitOrExcess": ${legal_reserve_deficit_excess},
                 "LegalReserveAreaToBeRestored": ${legal_reserve_area_to_recompose},
                 "PermanentPreservationAreasToBeRestored": ${permanent_preservation_areas_to_recompose},
                 "RestrictedUseAreaToBeRestored": ${restricted_use_area_to_recompose},
                 "EmbarggedAreaDescription": "${embargoed_area_description}",
                 "EmbarggedAreaProcessingDate": "${embargoed_area_processing_date}",
                 "EmbarggedAreaOverlap": ${embargoed_area_overlap},
                 "EmbarggedAreaOverlapPercentage": ${embargoed_area_overlap_percentage},
                 "ConservationUnitDescription": "${conservation_unit_description}",
                 "ConservationUnitProcessingDate": "${conservation_unit_processing_date}",
                 "ConservationUnitOverlapArea": ${conservation_unit_overlap_area},
                 "ConservationUnitOverlapPercentage": ${conservation_unit_overlap_percentage}
              }
          }
     ', '2024-10-24 12:32:38.065994', NULL);




     INSERT INTO certify.credential_template (context, credential_type, template, cr_dtimes, upd_dtimes)
     VALUES (
         'https://www.w3.org/ns/credentials/v2',
         'RegistrationReceiptCredential,VerifiableCredential',
         '{
              "@context": [
                      "https://www.w3.org/ns/credentials/v2",
                      "https://mosip.github.io/inji-config/contexts/landregistry-registration-receipt-context.json",
                      "https://w3id.org/security/suites/ed25519-2020/v1"
              ],
              "issuer": "${_issuer}",
              "type": [
                  "VerifiableCredential",
                  "RegistrationReceiptCredential"
              ],
              "validFrom": "${validFrom}",
              "validUntil": "${validUntil}",
              "credentialSubject": {
                 "NumberOfCAR": "${car_registration_number}",
                 "RegistrationDate": "${registration_date}",
                 "RuralPropertyName": "${rural_property_name}",
                 "Municipality": "${municipality}",
                 "Latitude": "${latitude}",
                 "Longitude": "${longitude}",
                 "TotalArea": ${total_area},
                 "FiscalModules": ${fiscal_modules},
                 "ProtocolCode": "${protocol_code}",
                 "CPF": "${cpf}",
                 "HolderName": "${holder_name}",
                 "TotalDeclaredArea": ${total_area_declared},
                 "AdministrativeEasementArea": ${administrative_easement_area},
                 "NetArea": ${net_area},
                 "ConsolidatedArea": ${consolidated_area},
                 "NativeVegetationRemnant": ${native_vegetation_remnant},
                 "LegalReserveArea": ${legal_reserve_area},
                 "PermanentPreservationArea": ${permanent_preservation_area},
                 "RestrictedUseArea": ${restricted_use_area}
              }
          }
     ', '2024-10-24 12:32:38.065994', NULL);

     INSERT INTO certify.credential_template (context, credential_type, template, cr_dtimes, upd_dtimes)
     VALUES (
         'https://www.w3.org/ns/credentials/v2',
         'LandStatementCredential,VerifiableCredential',
         '{
              "@context": [
                      "https://www.w3.org/ns/credentials/v2",
                      "https://mosip.github.io/inji-config/contexts/landregistry-statement-context.json",
                      "https://w3id.org/security/suites/ed25519-2020/v1"
              ],
              "issuer": "${_issuer}",
              "type": [
                  "VerifiableCredential",
                  "LandStatementCredential"
              ],
              "validFrom": "${validFrom}",
              "validUntil": "${validUntil}",
              "credentialSubject": {
                 "NumberOfCAR": "${car_registration_number}",
                 "RegistrationDate": "${registration_date}",
                 "LastModificationDate": "${date_of_last_amendment}",
                 "RuralPropertyArea": ${rural_property_area},
                 "Latitude": "${latitude}",
                 "Longitude": "${longitude}",
                 "Municipality": "${municipality}",
                 "ExternalCondition": "${external_condition}",
                 "RegistrationStatus": "${registration_status}",
                 "PRACondition": "${pra_condition}",
                 "GroundCoverage": "${land_cover}",
                 "NativeVegetationRemnantArea": ${native_vegetation_remnant_area},
                 "ConsolidatedRuralArea": ${consolidated_rural_area},
                 "AdministrativeEasementArea": ${administrative_easement_area},
                 "LegalReserveLocation": "${location_of_legal_reserve}",
                 "RegisteredLegalReserveArea": ${registered_legal_reserve_area},
                 "GeoreferencedLegalReserveArea": ${georeferenced_legal_reserve_area},
                 "ApprovedUnregisteredLegalReserveArea": ${approved_legal_reserve_area_not_registered},
                 "ProposedLegalReserveArea": ${proposed_legal_reserve_area},
                 "TotalDeclaredLegalReserve": ${total_legal_reserve_declared},
                 "PermanentPreservationAreas": ${permanent_preservation_areas_app},
                 "APPInConsolidatedRuralArea": ${app_in_consolidated_rural_area},
                 "APPInNativeVegetationRemnantArea": ${app_in_native_vegetation_remnant_area},
                 "RestrictedUseAreas": ${restricted_use_areas},
                 "LegalReserveDeficitOrExcess": ${legal_reserve_deficit_excess},
                 "LegalReserveAreaToBeRestored": ${legal_reserve_area_to_recompose},
                 "PermanentPreservationAreasToBeRestored": ${permanent_preservation_areas_to_recompose},
                 "RestrictedUseAreaToBeRestored": ${restricted_use_area_to_recompose},
                 "EmbarggedAreaDescription": "${embargoed_area_description}",
                 "EmbarggedAreaProcessingDate": "${embargoed_area_processing_date}",
                 "EmbarggedAreaOverlap": ${embargoed_area_overlap},
                 "EmbarggedAreaOverlapPercentage": ${embargoed_area_overlap_percentage},
                 "ConservationUnitDescription": "${conservation_unit_description}",
                 "ConservationUnitProcessingDate": "${conservation_unit_processing_date}",
                 "ConservationUnitOverlapArea": ${conservation_unit_overlap_area},
                 "ConservationUnitOverlapPercentage": ${conservation_unit_overlap_percentage}
              }
          }
     ', '2024-10-24 12:32:38.065994', NULL);
