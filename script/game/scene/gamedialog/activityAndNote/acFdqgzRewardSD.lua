
-- 放大器共振 抽奖奖励展示
acFdqgzRewardSD=newSmallDialog:new()

function acFdqgzRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- G_ap("public/seaDrillWar/seaDrillWar")
    -- G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end

function acFdqgzRewardSD:dispose()
    -- G_rp("public/seaDrillWar/seaDrillWar")
    -- G_rp("boatImage/newUI2/newUI_iconFlicker")
end

function acFdqgzRewardSD:initOtherParams(params)
    if params.clintres then
        self.clintres = params.clintres
    end
end

function acFdqgzRewardSD:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-50), getlocal("activity_wheelFortune4_reward"), G_getLS(22,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", isBold=true})

    local posXTb = G_getIconSequencePosx(1, 105, 70, 5)
    for k, v in pairs(self.clintres[2]) do
        local item = FormatItem(v,nil,true)[1]
        local iconW = 80
        local iconSp = G_addItem(self.bgLayer, self.layerNum, ccp(posXTb[(k-1)%5+1],self.dialogHeight-100-110*math.floor((k-1)/5)), iconW, item, {anchorCcp=ccp(0,1),touchNum=5,isShowNum=true})

        -- if self.clintres[4] then
        --     for kk, vv in pairs(self.clintres[4]) do
        --         if vv == k then
        --             G_addRectFlicker3(self.bgLayer,5,iconW,iconW,ccp(G_getPx(iconSp)+iconW/2,G_getPy(iconSp)-iconW/2),5)       
        --         end 
        --     end
        -- end
    end

    self.blackTouchCloseBg:setTouchPriority(- (self.layerNum - 1) * 20 - 3)
end


