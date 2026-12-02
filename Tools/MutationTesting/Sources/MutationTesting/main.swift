do {
    try MutationTestCommand.run()
} catch {
    Progress.stop(because: error)
}
