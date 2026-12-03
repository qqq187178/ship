
-- 联合军演 侦查报告
unionDrillScoutReportDialog=commonDialog:new()

function unionDrillScoutReportDialog:new(eid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.reportId = eid

    return nc
end

function unionDrillScoutReportDialog:initTableView()

    local reportInfo = unionDrillVoApi:getScoutReportData(self.reportId)

    local troop = reportInfo.content

    self.panelLineBg:setVisible(false)

    local yDiff = G_getLS(35,20)

    local infoHeaderBg = LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20,20,10,10),function()end)
    infoHeaderBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,60))
    infoHeaderBg:setAnchorPoint(ccp(0.5,1))
    infoHeaderBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-120)
    self.bgLayer:addChild(infoHeaderBg)

    local infoHeaderLb = GetTTFLabelWrap(getlocal("city_info_targetInfo"),G_t5,CCSizeMake(infoHeaderBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    infoHeaderLb:setAnchorPoint(ccp(0.5,0.5))
    infoHeaderLb:setPosition(getCenterPoint(infoHeaderBg))
    infoHeaderBg:addChild(infoHeaderLb)

    local infoLb1 = GetTTFLabelWrap(getlocal("unionDrill_scoutFont1"),G_t4,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    infoLb1:setAnchorPoint(ccp(0,1))
    infoLb1:setPosition(50,infoHeaderBg:getPositionY()-infoHeaderBg:getContentSize().height-yDiff)
    self.bgLayer:addChild(infoLb1)

    local nameStr = ""
    if troop.info.islandKey and troop.info.name then
        nameStr = unionDrillVoApi:getNpcName(troop.info.islandKey,troop.info.name)
    end
    local infoNameLb = GetTTFLabel(nameStr.."("..troop.info.place[1]..","..troop.info.place[2]..")",G_t5)
    infoNameLb:setAnchorPoint(ccp(0,0.5))
    infoNameLb:setPosition(infoLb1:getPositionX()+infoLb1:getContentSize().width,infoLb1:getPositionY()-infoLb1:getContentSize().height/2)
    self.bgLayer:addChild(infoNameLb)

    local infoLb2 = GetTTFLabelWrap(getlocal("unionDrill_scoutFont2"),G_t4,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    infoLb2:setAnchorPoint(ccp(0,1))
    infoLb2:setPosition(50,infoLb1:getPositionY()-infoLb1:getContentSize().height-20)
    self.bgLayer:addChild(infoLb2)

    local infoDateLb = GetTTFLabel(G_getDateStr(troop.info.ts,true,true),G_t5)
    infoDateLb:setAnchorPoint(ccp(0,0.5))
    infoDateLb:setPosition(infoLb2:getPositionX()+infoLb2:getContentSize().width,infoLb2:getPositionY()-infoLb2:getContentSize().height/2)
    self.bgLayer:addChild(infoDateLb)

    local infoLb3 = GetTTFLabelWrap(getlocal("unionDrill_scoutFont3"),G_t4,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    infoLb3:setAnchorPoint(ccp(0,1))
    infoLb3:setPosition(50,infoLb2:getPositionY()-infoLb2:getContentSize().height-20)
    self.bgLayer:addChild(infoLb3)

    local infoPowerLb = GetTTFLabel(FormatNumber(troop.info.fc),G_t5)
    infoPowerLb:setAnchorPoint(ccp(0,0.5))
    infoPowerLb:setPosition(infoLb3:getPositionX()+infoLb3:getContentSize().width,infoLb3:getPositionY()-infoLb3:getContentSize().height/2)
    self.bgLayer:addChild(infoPowerLb)

    local troopHeaderBg = LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20,20,10,10),function()end)
    troopHeaderBg:setContentSize(CCSizeMake(infoHeaderBg:getContentSize().width,infoHeaderBg:getContentSize().height))
    troopHeaderBg:setAnchorPoint(ccp(0.5,1))
    troopHeaderBg:setPosition(G_VisibleSizeWidth/2,infoLb3:getPositionY()-infoLb3:getContentSize().height-35)
    self.bgLayer:addChild(troopHeaderBg)

    local troopHeaderLb = GetTTFLabelWrap(getlocal("allianceDomain_scout_troop_info"),G_t5,CCSizeMake(troopHeaderBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    troopHeaderLb:setAnchorPoint(ccp(0.5,0.5))
    troopHeaderLb:setPosition(getCenterPoint(troopHeaderBg))
    troopHeaderBg:addChild(troopHeaderLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0,1))
    blackBg:setContentSize(CCSize(G_VisibleSizeWidth-24,490))
    blackBg:setPosition(12,troopHeaderBg:getPositionY()-troopHeaderBg:getContentSize().height-yDiff)
    self.bgLayer:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    if troop.heroList then
        heroVoApi:setHeroListForDisplay(1007, troop.heroList)
    end
    local function switchTab(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(1007,blackBg,self.layerNum,switchTab,nil,nil,true,blackBg:getContentSize().height-5)
    if troop and troop.defendShip then
        G_updateSelectTankLayer(1007,blackBg,self.layerNum,1,troop.defendShip,troop.hero)
    end

end

function unionDrillScoutReportDialog:dispose()
    heroVoApi:setHeroListForDisplay(1007, nil)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end
