import { after, before, beforeEach, describe, it } from 'node:test';
import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  arrayUnion,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';

const __dirname = dirname(fileURLToPath(import.meta.url));
const RULES_PATH = resolve(__dirname, '../firestore.rules');
const PROJECT_ID = 'creaflow-app';

const AGENCY_ID = 'agency-1';
const OTHER_AGENCY_ID = 'agency-2';
const JOIN_CODE = 'CRE123456';
const PM_UID = 'pm-uid';
const MEMBER_UID = 'member-uid';
const OTHER_MEMBER_UID = 'other-member-uid';
const OUTSIDER_UID = 'outsider-uid';

let testEnv;

function dbAs(uid) {
  return testEnv.authenticatedContext(uid).firestore();
}

function dbAnon() {
  return testEnv.unauthenticatedContext().firestore();
}

async function seedAgencyAndUsers() {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const now = Timestamp.now();

    await setDoc(doc(db, 'agencies', AGENCY_ID), {
      name: 'CreaFlow Studio',
      tagline: 'Creative Agency',
      description: 'Agensi desain digital',
      joinCode: JOIN_CODE,
      ownerId: PM_UID,
      createdAt: now,
    });

    await setDoc(doc(db, 'joinCodes', JOIN_CODE), {
      agencyId: AGENCY_ID,
    });

    await setDoc(doc(db, 'users', PM_UID), {
      name: 'Raka PM',
      email: 'pm@creaflow.id',
      phone: '081234567890',
      jobTitle: 'Project Manager',
      role: 'pm',
      agencyId: AGENCY_ID,
      createdAt: now,
    });

    await setDoc(doc(db, 'users', MEMBER_UID), {
      name: 'Dina Desainer',
      email: 'dina@creaflow.id',
      phone: '081234567891',
      jobTitle: 'UI Designer',
      role: 'member',
      agencyId: AGENCY_ID,
      createdAt: now,
    });

    await setDoc(doc(db, 'users', OTHER_MEMBER_UID), {
      name: 'Bima Motion',
      email: 'bima@creaflow.id',
      phone: '081234567892',
      jobTitle: 'Motion Designer',
      role: 'member',
      agencyId: AGENCY_ID,
      createdAt: now,
    });

    await setDoc(doc(db, 'agencies', OTHER_AGENCY_ID), {
      name: 'Other Studio',
      tagline: 'Other',
      description: 'Agensi lain',
      joinCode: 'OTH999999',
      ownerId: OUTSIDER_UID,
      createdAt: now,
    });

    await setDoc(doc(db, 'users', OUTSIDER_UID), {
      name: 'Orang Luar',
      email: 'outsider@other.id',
      phone: '081200000000',
      jobTitle: 'Project Manager',
      role: 'pm',
      agencyId: OTHER_AGENCY_ID,
      createdAt: now,
    });
  });
}

describe('CreaFlow Firestore Security Rules', () => {
  before(async () => {
    const [host, portStr] = (
      process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8080'
    ).split(':');
    testEnv = await initializeTestEnvironment({
      projectId: PROJECT_ID,
      firestore: {
        rules: readFileSync(RULES_PATH, 'utf8'),
        host,
        port: Number(portStr),
      },
    });
  });

  beforeEach(async () => {
    await testEnv.clearFirestore();
  });

  after(async () => {
    await testEnv.cleanup();
  });

  describe('Registrasi PM, joinCodes, dan Registrasi Member', () => {
    it('mengizinkan batch registrasi PM (agencies + joinCodes + users role pm)', async () => {
      const db = dbAs(PM_UID);
      const now = Timestamp.now();
      const batch = writeBatch(db);

      batch.set(doc(db, 'agencies', AGENCY_ID), {
        name: 'CreaFlow Studio',
        tagline: 'Creative Agency',
        description: 'Agensi desain digital',
        joinCode: JOIN_CODE,
        ownerId: PM_UID,
        createdAt: now,
      });

      batch.set(doc(db, 'joinCodes', JOIN_CODE), {
        agencyId: AGENCY_ID,
      });

      batch.set(doc(db, 'users', PM_UID), {
        name: 'Raka PM',
        email: 'pm@creaflow.id',
        phone: '081234567890',
        jobTitle: 'Project Manager',
        role: 'pm',
        agencyId: AGENCY_ID,
        createdAt: now,
      });

      await assertSucceeds(batch.commit());
    });

    it('menolak batch registrasi PM jika ownerId bukan uid pengirim', async () => {
      const db = dbAs(PM_UID);
      const now = Timestamp.now();
      const batch = writeBatch(db);

      batch.set(doc(db, 'agencies', AGENCY_ID), {
        name: 'CreaFlow Studio',
        tagline: 'Creative Agency',
        description: 'Agensi desain digital',
        joinCode: JOIN_CODE,
        ownerId: MEMBER_UID,
        createdAt: now,
      });
      batch.set(doc(db, 'joinCodes', JOIN_CODE), { agencyId: AGENCY_ID });
      batch.set(doc(db, 'users', PM_UID), {
        name: 'Raka PM',
        email: 'pm@creaflow.id',
        phone: '081234567890',
        jobTitle: 'Project Manager',
        role: 'pm',
        agencyId: AGENCY_ID,
        createdAt: now,
      });

      await assertFails(batch.commit());
    });

    it('mengizinkan get joinCodes tanpa login, tetapi menolak list, update, dan delete', async () => {
      await seedAgencyAndUsers();
      const anonDb = dbAnon();
      const memberDb = dbAs(MEMBER_UID);

      await assertSucceeds(getDoc(doc(anonDb, 'joinCodes', JOIN_CODE)));
      await assertFails(getDocs(collection(anonDb, 'joinCodes')));
      await assertFails(getDocs(collection(memberDb, 'joinCodes')));
      await assertFails(
        updateDoc(doc(dbAs(PM_UID), 'joinCodes', JOIN_CODE), {
          agencyId: OTHER_AGENCY_ID,
        }),
      );
      await assertFails(deleteDoc(doc(dbAs(PM_UID), 'joinCodes', JOIN_CODE)));
    });

    it('mengizinkan registrasi Member (role member) dan user baru get doc dirinya sendiri', async () => {
      await seedAgencyAndUsers();
      const newMemberUid = 'new-member-uid';
      const db = dbAs(newMemberUid);

      // Saat dokumen users/{uid} belum ada, user tetap boleh get dokumennya sendiri.
      await assertSucceeds(getDoc(doc(db, 'users', newMemberUid)));

      await assertSucceeds(
        setDoc(doc(db, 'users', newMemberUid), {
          name: 'Sari Ilustrator',
          email: 'sari@creaflow.id',
          phone: '081299998888',
          jobTitle: 'Illustrator',
          role: 'member',
          agencyId: AGENCY_ID,
          createdAt: Timestamp.now(),
        }),
      );
    });

    it('menolak registrasi Member yang mencoba mendaftar sebagai pm atau ke agensi fiktif', async () => {
      await seedAgencyAndUsers();
      const attackerUid = 'attacker-uid';
      const db = dbAs(attackerUid);

      await assertFails(
        setDoc(doc(db, 'users', attackerUid), {
          name: 'Attacker',
          email: 'attacker@creaflow.id',
          phone: '081200001111',
          jobTitle: 'Fake PM',
          role: 'pm',
          agencyId: AGENCY_ID,
          createdAt: Timestamp.now(),
        }),
      );

      await assertFails(
        setDoc(doc(db, 'users', attackerUid), {
          name: 'Attacker',
          email: 'attacker@creaflow.id',
          phone: '081200001111',
          jobTitle: 'Member',
          role: 'member',
          agencyId: 'agency-tidak-ada',
          createdAt: Timestamp.now(),
        }),
      );
    });
  });

  describe('Anti-eskalasi role & proteksi profil pengguna', () => {
    beforeEach(async () => {
      await seedAgencyAndUsers();
    });

    it('menolak member mengubah role dirinya menjadi pm, mengubah agencyId, atau mengubah email', async () => {
      const memberDb = dbAs(MEMBER_UID);
      const userRef = doc(memberDb, 'users', MEMBER_UID);

      await assertFails(updateDoc(userRef, { role: 'pm' }));
      await assertFails(updateDoc(userRef, { agencyId: OTHER_AGENCY_ID }));
      await assertFails(updateDoc(userRef, { email: 'baru@creaflow.id' }));
    });

    it('mengizinkan member memperbarui nama, phone, dan jobTitle miliknya sendiri', async () => {
      const memberDb = dbAs(MEMBER_UID);
      const userRef = doc(memberDb, 'users', MEMBER_UID);

      await assertSucceeds(
        updateDoc(userRef, {
          name: 'Dina Senior',
          phone: '081999999999',
          jobTitle: 'Lead UI Designer',
        }),
      );
    });

    it('mengizinkan list anggota dalam satu agensi dan menolak akses lintas agensi', async () => {
      const memberDb = dbAs(MEMBER_UID);

      await assertSucceeds(
        getDocs(
          query(
            collection(memberDb, 'users'),
            where('agencyId', '==', AGENCY_ID),
          ),
        ),
      );

      await assertFails(getDoc(doc(memberDb, 'users', OUTSIDER_UID)));
      await assertFails(getDocs(collection(memberDb, 'users')));
    });
  });

  describe('Otorisasi Workspace & Task', () => {
    beforeEach(async () => {
      await seedAgencyAndUsers();
    });

    it('menolak member membuat workspace atau task, tetapi mengizinkan PM', async () => {
      const memberDb = dbAs(MEMBER_UID);
      const pmDb = dbAs(PM_UID);
      const now = Timestamp.now();

      const wsPayload = {
        name: 'Klien Kopi Nusantara',
        description: 'Rebranding visual',
        accentIndex: 0,
        createdAt: now,
        createdBy: PM_UID,
      };

      const taskPayload = {
        workspaceId: 'ws-1',
        title: 'Desain Logo Utama',
        description: 'Buat 3 alternatif logo',
        category: 'Desain Logo',
        startDate: now,
        deadline: now,
        priority: 'high',
        status: 'inProgress',
        stage: 'brief',
        assigneeIds: [MEMBER_UID],
        memberIds: [],
        involvedIds: [MEMBER_UID],
        createdBy: PM_UID,
        updatedAt: now,
      };

      await assertFails(
        setDoc(doc(memberDb, 'agencies', AGENCY_ID, 'workspaces', 'ws-1'), {
          ...wsPayload,
          createdBy: MEMBER_UID,
        }),
      );
      await assertSucceeds(
        setDoc(doc(pmDb, 'agencies', AGENCY_ID, 'workspaces', 'ws-1'), wsPayload),
      );

      await assertFails(
        setDoc(doc(memberDb, 'agencies', AGENCY_ID, 'tasks', 'task-1'), {
          ...taskPayload,
          createdBy: MEMBER_UID,
        }),
      );
      await assertSucceeds(
        setDoc(doc(pmDb, 'agencies', AGENCY_ID, 'tasks', 'task-1'), taskPayload),
      );
    });

    it('member hanya bisa get/list task dengan uid di involvedIds dan gagal membaca task member lain', async () => {
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        const db = ctx.firestore();
        const now = Timestamp.now();

        await setDoc(doc(db, 'agencies', AGENCY_ID, 'tasks', 'task-mine'), {
          workspaceId: 'ws-1',
          title: 'Tugas Dina',
          category: 'Design',
          startDate: now,
          deadline: now,
          status: 'inProgress',
          stage: 'brief',
          assigneeIds: [MEMBER_UID],
          memberIds: [],
          involvedIds: [MEMBER_UID],
        });

        await setDoc(doc(db, 'agencies', AGENCY_ID, 'tasks', 'task-other'), {
          workspaceId: 'ws-1',
          title: 'Tugas Bima',
          category: 'Motion',
          startDate: now,
          deadline: now,
          status: 'inProgress',
          stage: 'brief',
          assigneeIds: [OTHER_MEMBER_UID],
          memberIds: [],
          involvedIds: [OTHER_MEMBER_UID],
        });
      });

      const memberDb = dbAs(MEMBER_UID);
      const pmDb = dbAs(PM_UID);

      await assertSucceeds(
        getDoc(doc(memberDb, 'agencies', AGENCY_ID, 'tasks', 'task-mine')),
      );
      await assertFails(
        getDoc(doc(memberDb, 'agencies', AGENCY_ID, 'tasks', 'task-other')),
      );

      await assertSucceeds(
        getDocs(
          query(
            collection(memberDb, 'agencies', AGENCY_ID, 'tasks'),
            where('involvedIds', 'array-contains', MEMBER_UID),
          ),
        ),
      );
      // Query list tanpa filter involvedIds ditolak untuk member, tetapi diizinkan untuk PM.
      await assertFails(
        getDocs(collection(memberDb, 'agencies', AGENCY_ID, 'tasks')),
      );
      await assertSucceeds(
        getDocs(collection(pmDb, 'agencies', AGENCY_ID, 'tasks')),
      );
    });
  });

  describe('Alur Submission & Review PM', () => {
    beforeEach(async () => {
      await seedAgencyAndUsers();
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        const db = ctx.firestore();
        const now = Timestamp.now();

        await setDoc(doc(db, 'agencies', AGENCY_ID, 'tasks', 'task-1'), {
          workspaceId: 'ws-1',
          title: 'Desain Landing Page',
          category: 'UI/UX',
          startDate: now,
          deadline: now,
          status: 'inProgress',
          stage: 'brief',
          assigneeIds: [MEMBER_UID],
          memberIds: [],
          involvedIds: [MEMBER_UID],
        });

        await setDoc(doc(db, 'agencies', AGENCY_ID, 'submissions', 'sub-1'), {
          taskId: 'task-1',
          authorId: MEMBER_UID,
          title: 'Draft V1',
          link: 'https://figma.com/file/draft-v1',
          createdAt: now,
          reviewStatus: 'pending',
          reviewerId: null,
          reviewMessage: null,
          reviewedAt: null,
          involvedIds: [MEMBER_UID],
        });
      });
    });

    it('mengizinkan member terlibat mengirim submission pending dan mengubah status task menjadi review', async () => {
      const memberDb = dbAs(MEMBER_UID);
      const now = Timestamp.now();

      await assertSucceeds(
        setDoc(doc(memberDb, 'agencies', AGENCY_ID, 'submissions', 'sub-2'), {
          taskId: 'task-1',
          authorId: MEMBER_UID,
          title: 'Draft V2',
          link: 'https://figma.com/file/draft-v2',
          createdAt: now,
          reviewStatus: 'pending',
          reviewerId: null,
          reviewMessage: null,
          reviewedAt: null,
          involvedIds: [MEMBER_UID],
        }),
      );

      await assertSucceeds(
        updateDoc(doc(memberDb, 'agencies', AGENCY_ID, 'tasks', 'task-1'), {
          status: 'review',
          stage: 'design',
          updatedAt: now,
        }),
      );
    });

    it('menolak member menyetujui task sendiri, mengubah field lain task, atau melakukan review submission', async () => {
      const memberDb = dbAs(MEMBER_UID);
      const otherMemberDb = dbAs(OTHER_MEMBER_UID);

      await assertFails(
        updateDoc(doc(memberDb, 'agencies', AGENCY_ID, 'tasks', 'task-1'), {
          status: 'done',
          stage: 'done',
        }),
      );

      await assertFails(
        updateDoc(doc(memberDb, 'agencies', AGENCY_ID, 'tasks', 'task-1'), {
          status: 'review',
          title: 'Judul Diubah Member',
        }),
      );

      // Member tidak boleh reviewSubmission (update submission).
      await assertFails(
        updateDoc(doc(memberDb, 'agencies', AGENCY_ID, 'submissions', 'sub-1'), {
          reviewStatus: 'approved',
          reviewerId: MEMBER_UID,
          reviewMessage: 'Auto ACC',
          reviewedAt: Timestamp.now(),
        }),
      );

      // Member yang tidak terlibat pada task tidak boleh membuat submission untuk task tersebut.
      await assertFails(
        setDoc(
          doc(otherMemberDb, 'agencies', AGENCY_ID, 'submissions', 'sub-x'),
          {
            taskId: 'task-1',
            authorId: OTHER_MEMBER_UID,
            title: 'Nyusup',
            link: 'https://example.com',
            createdAt: Timestamp.now(),
            reviewStatus: 'pending',
            involvedIds: [MEMBER_UID],
          },
        ),
      );
    });

    it('mengizinkan PM melakukan update submission untuk menyetujui atau meminta revisi', async () => {
      const pmDb = dbAs(PM_UID);
      const now = Timestamp.now();

      await assertSucceeds(
        updateDoc(doc(pmDb, 'agencies', AGENCY_ID, 'submissions', 'sub-1'), {
          reviewStatus: 'revision',
          reviewerId: PM_UID,
          reviewMessage: 'Perbesar kontras tombol utama.',
          reviewedAt: now,
        }),
      );

      await assertSucceeds(
        updateDoc(doc(pmDb, 'agencies', AGENCY_ID, 'submissions', 'sub-1'), {
          reviewStatus: 'approved',
          reviewerId: PM_UID,
          reviewMessage: 'Mantap, disetujui.',
          reviewedAt: now,
        }),
      );
    });
  });

  describe('Proteksi Activities (readBy & visibleTo)', () => {
    beforeEach(async () => {
      await seedAgencyAndUsers();
      await testEnv.withSecurityRulesDisabled(async (ctx) => {
        const db = ctx.firestore();
        const now = Timestamp.now();

        await setDoc(doc(db, 'agencies', AGENCY_ID, 'activities', 'act-task'), {
          type: 'taskCreated',
          actorId: PM_UID,
          subject: 'Desain Logo',
          createdAt: now,
          taskId: 'task-1',
          workspaceId: 'ws-1',
          readBy: [PM_UID],
          visibleTo: [MEMBER_UID],
        });

        await setDoc(doc(db, 'agencies', AGENCY_ID, 'activities', 'act-all'), {
          type: 'workspaceCreated',
          actorId: PM_UID,
          subject: 'Klien Baru',
          createdAt: now,
          taskId: null,
          workspaceId: 'ws-1',
          readBy: [],
          visibleTo: ['all'],
        });
      });
    });

    it('member hanya bisa menandai readBy dan gagal mengubah field lain atau menghapus readBy yang ada', async () => {
      const memberDb = dbAs(MEMBER_UID);
      const actRef = doc(memberDb, 'agencies', AGENCY_ID, 'activities', 'act-task');

      await assertSucceeds(
        updateDoc(actRef, {
          readBy: arrayUnion(MEMBER_UID),
        }),
      );

      await assertFails(
        updateDoc(actRef, {
          readBy: [MEMBER_UID], // menghapus PM_UID yang sudah ada di readBy
        }),
      );

      await assertFails(
        updateDoc(actRef, {
          subject: 'Diubah Member',
        }),
      );

      await assertFails(
        updateDoc(actRef, {
          visibleTo: ['all'],
        }),
      );
    });

    it('member hanya bisa membaca aktivitas yang visibleTo dirinya atau all', async () => {
      const otherMemberDb = dbAs(OTHER_MEMBER_UID);

      await assertFails(
        getDoc(doc(otherMemberDb, 'agencies', AGENCY_ID, 'activities', 'act-task')),
      );
      await assertSucceeds(
        getDoc(doc(otherMemberDb, 'agencies', AGENCY_ID, 'activities', 'act-all')),
      );
    });
  });
});
