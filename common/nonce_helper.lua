return {
    count = 0,
    nextNonce = 0,
    dict = {},

    get = function(self)
        self.nextNonce = self.nextNonce + 1
        self.dict[self.nextNonce] = true
        self.count = self.count + 1
        return self.nextNonce
    end,

    remove = function(self, nonce)
        if self.dict[nonce] then
            table.remove(self.dict, nonce)
            self.count = self.count - 1
        end
    end
}
