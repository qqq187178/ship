-- 王者之争 王者之证（战令）第5页 王者任务
kingBattleOrderDialogTab5=commonDialog:new()

function kingBattleOrderDialogTab5:new(topSp)
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.topSp = topSp
    return nc
end 

function kingBattleOrderDialogTab5:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setOpacity(0)
    self.contentBg:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    self.bgLayer:addChild(self.contentBg)

    local bgSp = G_addSp_noPlist(self.contentBg, "public/kingBattle/kingBattle_banner1.png", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})
    bgSp:setOpacity(80)

    local st = kingBattleVoApi:getMatchSt()
    local activeDays = kingBattleVoApi:getActiveCfg("activeDays")
    local dateStr = G_getDateStr(st) .. " ~ " .. G_getDateStr(st+activeDays*kingBattleVoApi:getOneDayTimes())
    local dateLb = G_addWrapLb(self.contentBg, ccp(G_SW/2,G_SH-G_is5x(175,165)), dateStr, G_getLS(22,18), 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    local infoItem = G_addInfoBtn(self.contentBg, self.layerNum, ccp(0,0), 4, "kingBattle_orderInfo",{touchNum=7,anchorCcp=ccp(0.5,0.5), paramTb=nil, childNum=1})
    infoItem:setPosition(G_SW-80, G_getPy(dateLb))

    self:initContent()
    return self.bgLayer
end

function kingBattleOrderDialogTab5:initContent()

    local taskList = kingBattleVoApi:getActiveCfg("xsndTaskList")
    
    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local v = taskList[tag]
        G_goToDialog(v.type,4,true)
    end
    
    local itemWidth = 100
    local propItem = FormatItem(kingBattleVoApi:getActiveCfg("dropReward"),nil,true)[1]
    for k,v in pairs(taskList) do
        local bgSp = G_addSp(self.contentBg, ccp(G_SW/2+math.pow(-1,k)*150, G_SH-G_is5x(255,220)-math.floor(k/3)*G_is5x(430,400)), "kingBattle_order_taskBg.png", {tag=k, anchorCcp=ccp(0.5,1), childNum=1, callFun=clickHandler,layerNum=self.layerNum, touchNum=2})
        local propItemSp = G_addItem(bgSp, self.layerNum, ccp(G_getW(bgSp)/2,G_getH(bgSp)-50), itemWidth, propItem, {showFdj=propItem.type=="p",touchNum=2,anchorCcp=ccp(0.5,1)})
        local taskDescLb = G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)-205), self:getTaskDescStr(v), G_getLS(22,18), 220, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        local gotoLb = G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)-300), getlocal("kingBattle_orderGoto"), G_getLS(22,18), 220, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end

end

function kingBattleOrderDialogTab5:getTaskDescStr(cfg)
    local str = ""
    if cfg.type == "sc" then
        str = getlocal("ac_xsnd_taskName_"..cfg.type, {cfg.value, getlocal("alienArms_shipColor"..cfg.quality)})
    elseif cfg.type == "cj2" then
        str = getlocal("ac_xsnd_taskName_"..cfg.type,{FormatNumber(cfg.value)})
    else
        str = getlocal("ac_xsnd_taskName_"..cfg.type,{cfg.value})
    end
    return str
end

function kingBattleOrderDialogTab5:dispose()
    G_rj("public/kingBattle/kingBattle_banner1.png")
end