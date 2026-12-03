-- 部队信息
acHhzfMapIslandInfoSD=smallDialog:new()
function acHhzfMapIslandInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acHhzfMapIslandInfoSD:init(layerNum,infoTb)
    self.layerNum = layerNum
    self.dialogWidth = 620
    self.dialogHeight = 920
    self.thisW = self.dialogWidth
    self.thisH = self.dialogHeight

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 50, 1, 1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-12,self.dialogHeight-closeBtnItem:getContentSize().height-10))
    dialogBg:addChild(self.closeBtn)

    local titleLb=GetTTFLabel(getlocal("allianceDomain_scout_troop_info"),25)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local sy = self.thisH - 80
    local titleSp1 = G_addSp(dialogBg, ccp(self.thisW*0.5, sy), "newUI_titleBkg1.png", {anchorCcp=ccp(0.5,0.5)})
    local titleLb1 = G_addLb(titleSp1, G_getC(titleSp1), getlocal("scout_content_target_info"), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
    sy = sy - 50

    -- 侦查地点：
    local stateLb = G_addLb(dialogBg, ccp(15,sy), infoTb.stateStr or "", G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    sy = sy - 28
    -- 资源总量：
    local resNumLb = G_addLb(dialogBg, ccp(15,sy), infoTb.resNumLb or "", G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    sy = sy - 28
    -- 驻守玩家：
    local stateLb = G_addLb(dialogBg, ccp(15,sy), infoTb.defName or "", G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    sy = sy - 28
    -- 剩余时间：
    local timeLb = G_addLb(dialogBg, ccp(15,sy), infoTb.timeStr or "", G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    sy = sy - 28
    -- 已采集：
    local getNumLb = G_addLb(dialogBg, ccp(15,sy), infoTb.getNumLb or "", G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
    sy = sy - 28

    local sy = self.thisH - 280
    local titleSp2 = G_addSp(dialogBg, ccp(self.thisW*0.5, sy-10), "newUI_titleBkg1.png", {anchorCcp=ccp(0.5,1), childNum=5})
    local titleLb2 = G_addLb(titleSp2, G_getC(titleSp2), getlocal("forceInformation"), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
    local contentSp = G_addScale9Sp(dialogBg, ccp(self.thisW*0.5, sy-10), "new_content_black.png",CCRect(9,9,2,2), CCSizeMake(self.thisW-4, sy), {anchorCcp=ccp(0.5,1), opacity=0})
    
    local ty=sy-30+90
    local posTb={ccp(175,ty-285), ccp(352,ty-372), ccp(526,ty-454), ccp(122,ty-469), ccp(298,ty-555), ccp(472,ty-636)}
    for k=1,6 do
        local bgSp = G_addSp(dialogBg, ccp(posTb[k].x-100,posTb[k].y), "troops_boatBkg.png", {anchorCcp=ccp(0,0)})
        local v = infoTb.troop[k]
        if v and v[1] then
            local shipId = tonumber(RemoveFirstChar(v[1]))
            local shipName = getlocal(tankCfg[shipId].name)
            --士兵图像
            local touchSp, plist = tankVoApi:getFleetPicSp2(shipId)
            local cx=G_getW(bgSp)*0.5
            local cy=G_getH(bgSp)*0.5
            touchSp:setPosition(cx,cy)
            touchSp:setTag(9000+k)
            bgSp:addChild(touchSp,3)

            cy2=cy-35
            G_addSp(bgSp, ccp(cx,cy2), "troops_boatNameBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=4, scale=1.2})
            G_addWrapLb(bgSp, ccp(cx,cy2), shipName, G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center"})
            G_addLb(bgSp, ccp(cx,cy2), v[2], 18, {anchorCcp=ccp(0.5,1), childNum=5})
        end
    end
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function acHhzfMapIslandInfoSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil
    self = nil

end




