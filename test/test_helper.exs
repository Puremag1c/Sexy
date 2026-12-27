# :tdlib needs the real binary, see test/tdl/real_binary_test.exs
ExUnit.start(exclude: [:tdlib])

Mox.defmock(Sexy.Bot.SessionMock, for: Sexy.Bot.Session)
