aiTroopsShowDialog = smallDialog:new()
function aiTroopsShowDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = G_SW - 40
    nc.thisH = G_SH - 300
    

    return nc
end

function aiTroopsShowDialog:init(layerNum, callBack, aiVo)
    
    self.layerNum = layerNum
    self.callBack=callBack
    self.aiVo=aiVo

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb56"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end
function aiTroopsShowDialog:initTableView()
    local allIdTb={}
    local allAiTb=aiTroopsCfg.aiList
    for k,v in pairs(allAiTb) do
        if v.quality==5 and v.isShow==1 then
            -- 临时代码，过了十月一打开
            -- test todo 
            print("jfdlsfjldsjfls", v.aid)
            if (v.aid=="a1905" or v.aid=="a2005") then
            else
                table.insert(allIdTb, v.aid)
            end
        end
    end
    self.allIdTb=allIdTb
    self.tvW=G_SW
    self.tvH=math.max(math.ceil(#self.allIdTb/3)*230, self.thisH-30)
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,5), self.layerNum+1, CCSizeMake(self.tvW, self.thisH-50), callFun, callFun2, self.tvH, self.tvLen)
end

function aiTroopsShowDialog:tvHandler(cell,idx,cellH)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/xxl/xxlPublic.plist")

    local allAiTb=aiTroopsCfg.aiList
    for k,v in pairs(self.allIdTb) do
        local hNum=math.ceil(k/3)
        local lNum=k%3==0 and 3 or k%3
        local px=15+(lNum-1)*190
        local py=self.tvH-hNum*230
        self:getCard(cell, ccp(px, py), allAiTb[v])
    end
end

function aiTroopsShowDialog:showInfoHandler(aiVo)
    local sd=aiTroopsInfoDialog2:new()
    sd:init(self.layerNum+2, nil, aiVo, true)
end

function aiTroopsShowDialog:getCard(parent, pos, aiCfg)
    local maxLv=50
    local maxQLv=25
    local function showInfoFun()
        if self.tv:getIsScrolled()==false then
            local aiVo=aiVo:new(aiCfg.aid, {maxLv, maxQLv})
            self:showInfoHandler(aiVo)
        end
    end
    local bkg=G_addSp(parent, pos, "ai_bkg_"..aiCfg.quality..".png" , {scale=0.98, layerNum=self.layerNum, callFun=showInfoFun, touchNum=5})

    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    G_addSp(bkg, ccp(25, bkgH-25), "ai_redBkg.png" , {anchorCcp=ccp(0.5,0.5)})
    G_addLb(bkg, ccp(25, bkgH-25), maxQLv, 18, {anchorCcp=ccp(0.5,0.5), childNum=3})
    G_addLb(bkg, ccp(55, bkgH-25), G_LV()..maxLv, 22, {anchorCcp=ccp(0,0.5)})
    -- G_addSp(bkg, ccp(G_getW(bkg)-5, bkgH-25), "ai_arrow.png" , {anchorCcp=ccp(1,0.5)})

    local aiVo=aiVo:new(aiCfg.aid, {maxLv, maxQLv})
    local strenList=aiVo.strenList
    local defSkillId=strenList.skill
    local defSkillCfg=aiTroopsCfg.skillList[defSkillId]

    local fColor=G_ColorAiTb[aiCfg.quality]
    local name=aiVo.name
    G_addWrapLb(bkg, ccp(5, 44), getlocal(aiCfg.name), G_getLS(16,14), bkgW-10, {anchorCcp=ccp(0,0.5), lbType="center", fColor=fColor})
    G_addWrapLb(bkg, ccp(5, 5), getlocal("alliance_boss_degree", {aiVo:getQD()}), G_getLS(16,14), bkgW-10, {anchorCcp=ccp(0,0), lbType="center"})
    G_addSp(bkg, G_getC(bkg, 0, 10), aiVo.infoIcon , {scale=0.45, anchorCcp=ccp(0.5,0.5)})
    G_addSp(bkg, ccp(G_getW(bkg)-30, 86),  defSkillCfg.icon, {scale=0.8, anchorCcp=ccp(0.5,0.5)})
end

function aiTroopsShowDialog:updateUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function aiTroopsShowDialog:dispose()
    self.thisW = nil
    self.thisH = nil
end
