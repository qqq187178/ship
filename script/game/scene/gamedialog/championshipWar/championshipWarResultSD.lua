-- 军团锦标赛 个人战通关数量展示弹板
championshipWarResultSD=newSmallDialog:new()

function championshipWarResultSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function championshipWarResultSD:initContent()
    local maxAutoFightNum, totalPassNum = championshipWarVoApi:getLastPassInfo()
    local lbParam = {
        {totalPassNum or 0}, -- 上期通关数
        {maxAutoFightNum or 0}, -- 连续3星通关数
        {maxAutoFightNum or 0} -- 可自动战斗至
    }

    G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1)})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-35, self.dialogHeight-85), 3, "championshipWar_autoInfo", {childNum=2, anchorCcp=ccp(0.5, 0.5), paramTb={}})
    -- 上期最佳
    local bestBg = G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-70), "champ_personal_best.png", {anchorCcp=ccp(0.5,1)})

    local bestLb = G_addLb(bestBg, ccp(bestBg:getContentSize().width/2, 38), getlocal("championshipWar_personal_best"), G_getLS(18,18), {anchorCcp=ccp(0.5,0.5), boldFlag=true})
    local bestNum = GetBMLabel(lbParam[1][1],G_FontAlliance)
    bestNum:setScale(0.45)
    bestNum:setPosition(bestBg:getContentSize().width / 2, 90)
    bestNum:setTag(10)
    bestBg:addChild(bestNum, 2)

    local lbBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-220), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-16, self.dialogHeight-310), {anchorCcp=ccp(0.5,1), chilNum=1})
    local lbBeginY = G_getH(lbBg) - 20
    local lbW = G_getW(lbBg)-20
    for i = 1, 3, 1 do
        local descLb = G_addWrapLb(lbBg, ccp(G_getW(lbBg)/2, lbBeginY), getlocal("championshipWar_passLb"..i, lbParam[i]), G_getLS(20,16), lbW, {anchorCcp=ccp(0.5, 1), lbType="center"})
        lbBeginY = lbBeginY - G_getH(descLb) - 15
    end

    -- 自动战斗按钮
    local function autoFight()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        championshipWarVoApi:showAutoFightTroopsDialog(nil, self.layerNum+1, self)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 50), getlocal("championshipWar_autoFight"), "newUI_btn4.png", "newUI_btn4.png", autoFight, {anchorCcp=ccp(0.5, 0.5)})
end

function championshipWarResultSD:dispose()
    self.layerNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end