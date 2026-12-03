infoStationTSInfo = smallDialog:new()
function infoStationTSInfo:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 600

    return nc
end


function infoStationTSInfo:dispose()
    self.thisW = nil
    self.thisH = nil
end

function infoStationTSInfo:init(layerNum, callFun)
    
    self.layerNum = layerNum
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
    
    local titleLb = GetTTFLabel(getlocal("infoStation_qbts"), 22)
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

function infoStationTSInfo:initTableView()
    local vo=infoStationVoApi:getVo()
    local curCfg=infoStationCfg.diffList[vo.alv+1]
    local iconBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-55), "infoStation_bkg3.png", {anchorCcp=ccp(0.5,1), opacity=155}) 

    local sy=self.thisH-100
    G_addWrapLb(self.bgLayer, ccp(10, sy), G_LV()..vo.alv, G_getLS(22,18), 200, {anchorCcp=ccp(0,0.5), lbType="center"})
    G_addSp(self.bgLayer, ccp(self.thisW*0.5, sy), "infoStation_arrow.png", {anchorCcp=ccp(0.5,0.5)})
    if vo.alv>=#infoStationCfg.diffList then
        G_addWrapLb(self.bgLayer, ccp(320, sy), getlocal("infoStation_max"), G_getLS(22,18), 200, {anchorCcp=ccp(0,0.5), lbType="center"})
    else
        G_addWrapLb(self.bgLayer, ccp(320, sy), G_LV()..(vo.alv+1), G_getLS(22,18), 200, {anchorCcp=ccp(0,0.5), lbType="center"})
    end

    sy=sy-50
    local mBkg=G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, sy), "newUI_bkg6.png", CCRect(25,25,1,1), CCSizeMake(self.thisW-10, 230), {anchorCcp=ccp(0.5,1), chilNum=1} )
    local mBkg2=G_addSp(mBkg, ccp(G_getW(mBkg)*0.5, G_getH(mBkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("infoStation_new_tips"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local iocnSp=G_addSp(mBkg, ccp(60, G_getH(mBkg)-70), "infoStation_icon.png", {anchorCcp=ccp(0,0.5)})
    G_addWrapLb(mBkg, ccp(60+100, G_getH(mBkg)-70), getlocal("infoStation_betterRd"), G_getLS(20,16), self.thisW-180, {anchorCcp=ccp(0,0.5), fColor=G_ColorBlue})

    local mBkg2=G_addSp(mBkg, ccp(G_getW(mBkg)*0.5, G_getPy(iocnSp)-40), "infoStation_titleBkg.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("ac_dybjj_lb9"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local rd = FormatItem(curCfg.upReward)
    local nBkgW=G_getW(mBkg)
    local itemW1=60
    local midW1=20
    local len1=#rd
    local sx=G_getCenterSx(nBkgW, itemW1, len1, midW1)
    
    for k,v in pairs(rd) do
        local hasNum=aiTroopsVoApi:getAiNum(v.key)
        local showNumStr="x"..FormatNumber(v.num)
        
        local icon=G_addItem(mBkg, self.layerNum+1, ccp(sx+(k-1)*(itemW1+midW1),20), itemW1, v, {anchorCcp=ccp(0.5,0), touchNum=5})
        G_addLb(icon, ccp(G_getW(icon)-3, 3), showNumStr, 25, {fColor=lbColor, anchorCcp=ccp(1,0)})
    end


    -- content
    local mBkg=G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, 90), "newUI_bkg6.png", CCRect(25,25,1,1), CCSizeMake(self.thisW-10, 120), {anchorCcp=ccp(0.5,0), chilNum=1} )
    local mBkg2=G_addSp(mBkg, ccp(G_getW(mBkg)*0.5, G_getH(mBkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("infoStation_lvNeed"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    local parmTb={}
    if curCfg.typeValue[1]==1 then
        local qName=getlocal("infoStation_quality"..curCfg.typeValue[3])
        parmTb={qName, curCfg.typeValue[2]}
    else
        parmTb={curCfg.typeValue[2], curCfg.typeValue[3]}
    end
    local taskName=getlocal("infoStation_task_name"..curCfg.typeValue[1], parmTb)..getlocal("ac_allianceshare_lab11",{math.min(vo.aexp, curCfg.typeValue[2]), curCfg.typeValue[2]})
    local color=vo.aexp>=curCfg.typeValue[2] and G_ColorEquipGreen or nil
    G_addWrapLb(mBkg, ccp(10, 50), taskName, G_getLS(20,18), G_getW(mBkg)-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=color})

    local function tsFun()
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.infostation~=nil then
                    local vo=infoStationVoApi:getVo()
                    vo:updateData(sData.data.infostation)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("infoStation_ts_success"),30)

                    local rdTb=infoStationCfg.diffList[vo.alv].upReward
                    FormatItem2(rdTb, nil, true)
                    if self.callFun then
                        self.callFun()
                    end
                    self:close()
                end
            end
        end
        socketHelper:infostation_upalv(onRequestEnd)
    end
    local function sureFun()
        self:close()
    end

    if vo.aexp>=curCfg.typeValue[2] then
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 25), getlocal("infoStation_ts"), "newUI_btn4.png","newUI_btn4.png", tsFun, {anchorCcp=ccp(0.5,0)})
    else
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, 25), getlocal("confirm"), "newUI_btn5.png","newUI_btn5.png", sureFun, {anchorCcp=ccp(0.5,0)})
    end
end


