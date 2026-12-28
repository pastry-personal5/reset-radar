import Foundation
import ResetRadarApplication
import ResetRadarDomain
import ResetRadarTestSupport
import Testing

@testable import ResetRadarMac

@Suite("Pairing device limit")
struct PairingDeviceLimitTests {
    @MainActor
    @Test func pairingReportsTheDeviceLimitUntilTheDeviceListChanges() async {
        let relay = FakeRelayGateway()
        relay.queueRegister(.outcome(.readerCapReached), .outcome(.unauthorized))
        let publisher = FakePublisherStore()
        publisher.seed {
            $0.lifecycle = .active
            $0.endpoint = URL(string: "https://synthetic.reset-radar.workers.dev")
            $0.publisherID = PublisherID(
                data: Data(repeating: 3, count: PublisherID.byteCount))
        }
        let secrets = FakeSecretStore()
        secrets.seed(.contentKey, SecretValue(Data(repeating: 4, count: 32)))
        secrets.seed(.adminToken, SecretValue(Data(repeating: 5, count: 32)))
        let model = PairingViewModel(
            pairing: PairReader(
                publisher: publisher, secrets: secrets, random: FakeSecretGenerator(),
                relay: relay, codec: FakePairingCodec(), clock: FakeAppClock()))

        await model.begin()
        #expect(model.deviceLimitReached)
        #expect(model.message?.contains("device limit") == true)
        model.deviceListChanged()
        #expect(!model.deviceLimitReached)

        await model.begin()
        #expect(!model.deviceLimitReached)
        #expect(model.message?.contains("relay setup") == true)
    }

    @Test func onlyReadersHeldByTheRelayCountTowardTheDeviceLimit() throws {
        func entry(_ byte: UInt8, _ status: RosterEntry.Status) throws -> RosterEntry {
            let id = try #require(
                ReaderID(data: Data(repeating: byte, count: ReaderID.byteCount)))
            return RosterEntry(readerID: id, name: nil, status: status)
        }
        let active = try entry(1, .activated)
        let unknown = try entry(2, .unknownOnThisMac)
        let pending = try entry(3, .pending(expiresAt: .distantFuture))
        let missing = try entry(4, .missingOnRelay)
        #expect([active, unknown, pending].fillsRelay)
        #expect(![active, unknown, missing].fillsRelay)
    }
}
