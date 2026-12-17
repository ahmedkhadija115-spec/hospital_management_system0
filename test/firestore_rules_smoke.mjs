const projectId = 'demo-hospital-management';
const authBase = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';
const firestoreBase =
  `http://127.0.0.1:8080/v1/projects/${projectId}/databases/(default)/documents`;
const documentPrefix =
  `projects/${projectId}/databases/(default)/documents`;
const checks = [];

async function request(url, method, body, token) {
  const response = await fetch(url, {
    method,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  const text = await response.text();
  return { response, data: text ? JSON.parse(text) : null };
}

function fields(values) {
  return Object.fromEntries(
    Object.entries(values).map(([key, value]) => [
      key,
      typeof value === 'string'
        ? { stringValue: value }
        : { timestampValue: value },
    ]),
  );
}

function write(path, values, fieldPaths) {
  return {
    update: {
      name: `${documentPrefix}/${path}`,
      fields: fields(values),
    },
    ...(fieldPaths ? { updateMask: { fieldPaths } } : {}),
  };
}

async function commit(writes, token) {
  return request(`${firestoreBase}:commit`, 'POST', { writes }, token);
}

async function createAccount(email, roleName) {
  const { response, data } = await request(
    `${authBase}/accounts:signUp?key=fake-api-key`,
    'POST',
    { email, password: 'LocalTest123!', returnSecureToken: true },
  );
  if (!response.ok) throw new Error(`Auth emulator signup failed: ${JSON.stringify(data)}`);
  return { uid: data.localId, token: data.idToken, email, roleName };
}

async function seedPatient(account) {
  const timestamp = new Date().toISOString();
  const result = await commit(
    [
      write(`users/${account.uid}`, {
        name: account.roleName,
        email: account.email,
        role: 'patient',
        createdAt: timestamp,
      }),
      write(`patients/${account.uid}`, {
        name: account.roleName,
        email: account.email,
        accountId: account.uid,
        assignedDoctorId: '',
        status: 'Active',
        createdAt: timestamp,
      }),
    ],
    account.token,
  );
  if (!result.response.ok) {
    throw new Error(`Patient profile batch failed: ${JSON.stringify(result.data)}`);
  }
}

async function expectDenied(label, operation) {
  const { response } = await operation;
  if (response.ok) throw new Error(`Expected Firestore to deny: ${label}`);
  checks.push(`denied: ${label}`);
}

async function main() {
  const patient = await createAccount('patient@test.invalid', 'Test Patient');
  const secondPatient = await createAccount(
    'other-patient@test.invalid',
    'Other Patient',
  );
  const admin = await createAccount('admin@test.invalid', 'Test Admin');
  const doctor = await createAccount('doctor@test.invalid', 'Test Doctor');
  await seedPatient(patient);
  await seedPatient(secondPatient);

  let result = await commit(
    [
      write(`users/${admin.uid}`, {
        name: admin.roleName,
        email: admin.email,
        role: 'administrator',
        createdAt: new Date().toISOString(),
      }),
      write(`users/${doctor.uid}`, {
        name: doctor.roleName,
        email: doctor.email,
        role: 'doctor',
        createdAt: new Date().toISOString(),
      }),
    ],
    'owner',
  );
  if (!result.response.ok) throw new Error('Emulator role seeding failed.');

  result = await commit(
    [
      write(`doctors/${doctor.uid}`, {
        name: doctor.roleName,
        email: doctor.email,
        accountId: doctor.uid,
      }),
      write(
        `patients/${patient.uid}`,
        { assignedDoctorId: doctor.uid },
        ['assignedDoctorId'],
      ),
    ],
    admin.token,
  );
  if (!result.response.ok) throw new Error('Admin linking failed.');
  checks.push('administrator links doctor and patient accounts');

  result = await request(
    `${firestoreBase}/patients/${patient.uid}`,
    'GET',
    null,
    doctor.token,
  );
  if (!result.response.ok) throw new Error('Assigned doctor could not read patient.');
  checks.push('assigned doctor reads linked patient');

  result = await request(
    `${firestoreBase}:runQuery`,
    'POST',
    {
      structuredQuery: {
        from: [{ collectionId: 'patients' }],
        where: {
          fieldFilter: {
            field: { fieldPath: 'assignedDoctorId' },
            op: 'EQUAL',
            value: { stringValue: doctor.uid },
          },
        },
      },
    },
    doctor.token,
  );
  if (!result.response.ok) throw new Error('Assigned patient query was denied.');
  checks.push('assigned doctor query is scoped by UID');

  result = await commit(
    [
      write('appointments/patient-booking', {
        patientId: patient.uid,
        doctorId: doctor.uid,
        patientName: patient.roleName,
        doctorName: doctor.roleName,
        status: 'Pending',
      }),
    ],
    patient.token,
  );
  if (!result.response.ok) throw new Error('Patient appointment booking failed.');
  checks.push('patient books a linked doctor');

  await expectDenied(
    'patient reads another patient profile',
    request(
      `${firestoreBase}/patients/${secondPatient.uid}`,
      'GET',
      null,
      patient.token,
    ),
  );

  await expectDenied(
    'doctor creates an appointment for an unassigned patient',
    commit(
      [
        write('appointments/unassigned-patient', {
          patientId: secondPatient.uid,
          doctorId: doctor.uid,
          status: 'Pending',
        }),
      ],
      doctor.token,
    ),
  );

  result = await commit(
    [
      write('medicalRecords/assigned', {
        patientId: patient.uid,
        doctorId: doctor.uid,
        diagnosis: 'Test diagnosis',
      }),
    ],
    doctor.token,
  );
  if (!result.response.ok) throw new Error('Doctor record create failed.');
  checks.push('doctor creates assigned patient record');

  await expectDenied(
    'doctor creates a record for an unassigned patient',
    commit(
      [
        write('medicalRecords/unassigned', {
          patientId: secondPatient.uid,
          doctorId: doctor.uid,
          diagnosis: 'Should be denied',
        }),
      ],
      doctor.token,
    ),
  );
  await expectDenied(
    'patient changes their own role',
    commit(
      [
        write(
          `users/${patient.uid}`,
          { role: 'administrator' },
          ['role'],
        ),
      ],
      patient.token,
    ),
  );
  await expectDenied(
    'patient edits clinical records',
    commit(
      [
        write(
          'medicalRecords/assigned',
          { diagnosis: 'Tampered' },
          ['diagnosis'],
        ),
      ],
      patient.token,
    ),
  );

  console.log(checks.join('\n'));
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
