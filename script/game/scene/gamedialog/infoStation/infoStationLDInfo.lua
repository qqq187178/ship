infoStationLDInfo = smallDialog:new()
function infoStationLDInfo:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 475

    return nc
end


function infoStationLDInfo:dispose()
    self.thisW = nil
    self.thisH = nil
end

function infoStationLDInfo:init(layerNum, tCfg, callFun)
    
    self.layerNum = layerNum
    self.tCfg=tCfg
    self.callFun=callFun

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("infoStation_ldsj"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

function infoStationLDInfo:initTableView()
    local vo=infoStationVoApi:getVo()
    local iconBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-55), "infoStation_bkg3.png", {anchorCcp=ccp(0.5,1), opacity=155}) 

    G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-60), "infoStation_ld.png", {anchorCcp=ccp(0.5,1)})

    -- left
    local bkgSp=G_addSp(self.bgLayer, ccp(10, 110), "infoStation_bkg2.png", {anchorCcp=ccp(0,0)})
    local sx=G_getW(bkgSp)*0.5
    local sy=G_getH(bkgSp)-15
    G_addLb(bkgSp, ccp(sx, sy), getlocal("infoStation_unlock", {vo.level}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    sy=sy-5

    local tb=infoStationCfg.radarList[vo.level].qualitys
    local hs=#tb>3 and 22 or 30
    for k,v in pairs(tb) do
        sy=sy-hs
        G_addLb(bkgSp, ccp(sx, sy), getlocal("infoStation_quality"..v), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorAiTb2[v]})
    end
    sy=sy-hs
    G_addLb(bkgSp, ccp(sx, sy), getlocal("infoStation_ld_refreshNum", {infoStationCfg.radarList[vo.level].limit}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    G_addSp(self.bgLayer, ccp(self.thisW*0.5, 210), "infoStation_arrow.png", {anchorCcp=ccp(0.5, 0.5), childNum=100})

    -- right
    local bkgSp=G_addSp(self.bgLayer, ccp(self.thisW-10, 110), "infoStation_bkg2.png", {anchorCcp=ccp(1,0)})
    local sx=G_getW(bkgSp)*0.5
    local sy=G_getH(bkgSp)-15

    local nextLv=vo.level+1
    if infoStationCfg.radarList[nextLv]==nil then
        G_addLb(bkgSp, ccp(sx, sy-86), getlocal("infoStation_max"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    else
        G_addLb(bkgSp, ccp(sx, sy), getlocal("infoStation_unlock", {nextLv}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
        sy=sy-5

        local tb=infoStationCfg.radarList[nextLv].qualitys
        local hs=#tb>3 and 25 or 30
        for k,v in pairs(tb) do
            sy=sy-hs
            G_addLb(bkgSp, ccp(sx, sy), getlocal("infoStation_quality"..v), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorAiTb2[v]})
        end
        sy=sy-hs
        G_addLb(bkgSp, ccp(sx, sy), getlocal("infoStation_ld_refreshNum", {infoStationCfg.radarList[nextLv].limit}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    end

    local function sureFun()
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 36), getlocal("confirm"), "newUI_btn1.png","newUI_btn1.png", sureFun, {anchorCcp=ccp(0.5,0)})
end


