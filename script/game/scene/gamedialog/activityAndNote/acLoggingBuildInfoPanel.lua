acLoggingBuildInfoPanel=commonDialog:new()

function acLoggingBuildInfoPanel:new(layerNum, goBackFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    self.goBackFun = goBackFun
  return nc
end

function acLoggingBuildInfoPanel:initTableView()
    if self.panelLineBg then
       self.panelLineBg:setVisible(false)
    end
    self.closeBtn:setVisible(false)
    self.titleLabel:setVisible(false)
    self.bgLayer:setOpacity(0)

    local spH = (G_SH-960)*0.5
    local dialogMask = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH-spH+150), "logging_buildInfoBkg.png", CCRect(13, 700, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,1), layerNum=self.layerNum, callFun=function()
            -- self.dialogMask:removeFromParentAndCleanup(true)
            -- self.dialogMask = nil
            -- self:close()
        end, childNum=1, touchNum=1})
    -- G_addScale9Sp(dialogMask, ccp(G_SW*0.5, G_SH), "logging_buildInfoBkg.png", CCRect(13, 700, 2, 2), CCSizeMake(G_SW, 700+spH), {anchorCcp=ccp(0.5,0)})


    -- 线条信息
    local sx = G_SW*0.5-30
    local sy = G_SH*0.5+160
    local leftLine = G_addSp(self.bgLayer, ccp(sx, sy), "logging_buildInfo_line.png", {anchorCcp=ccp(0,0), childNum=1, scaleX=-1})
    local lw = G_getW(leftLine)
    local lh = G_getH(leftLine)

    local nameBkg = G_addSp(self.bgLayer, ccp(sx-lw+30, sy+lh+2), "logging_build_line_bkg2.png", {anchorCcp=ccp(1,0), childNum=1})
    G_addLb(nameBkg, G_getC(nameBkg), getlocal("acLogging_build1_name"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    local bkgH=124
    local blv = acLoggingVoApi:getAcVo().bk[1]
    local infoBkg=G_addScale9Sp(self.bgLayer, ccp(sx-lw+50, sy+lh-8), "logging_build_line_bkg.png", CCRect(80, 60, 1, 1), CCSizeMake(188, bkgH), {anchorCcp=ccp(1,1)} )
    G_addLb(infoBkg, ccp(10, bkgH-25), getlocal("newUI_speed_lb30"), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3, fColor=ccc3(168,168,168)})
    G_addLb(infoBkg, ccp(10, bkgH-30-30), G_LV()..blv, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3, fColor=ccc3(168,168,168)})

    -- 底部信息
    self.bkgSp = G_addSp(self.bgLayer, ccp(0, 0), "logging_build_info_bkg.png", {anchorCcp=ccp(0,0), childNum=1})
    local bw = G_getW(self.bkgSp)
    local bh = G_getH(self.bkgSp)
    G_addLb(self.bkgSp, ccp(bw*0.5, bh-60), getlocal("acLogging_build1_title"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=ccc3(246,220,161)})

    self.maskSp=G_addScale9Sp(self.bgLayer, ccp(0,bh-100), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, callFun=function()
        self.maskSp:removeFromParentAndCleanup(true)
        self.maskSp = nil
        self:close()
        self.goBackFun()
    end, touchNum=1, opacity=0} )
    
    self.lvInfoTv = self:getBuildInfoByLevel()
    self:addLvInfo()
end

function acLoggingBuildInfoPanel:eventHandler(handler,fn,idx,cel)
    local cellH = 34
    if fn=="numberOfCellsInTableView" then
        return #self.lvInfoTv-1
     elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, cellH)
     elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            if idx%2==1 then
                G_addSp(cell, ccp(G_SW*0.5, 0), "logging_build_info_line1.png", {anchorCcp=ccp(0.5,0), childNum=1})
            end

            local infoTb = self.lvInfoTv[idx+2]
            for k,v in pairs(infoTb) do
                local str, sx, fsize, fColor, lbw = v[1], v[2], v[3], v[4], v[5]
                G_addWrapLb(cell, ccp(sx, cellH*0.5), str, fsize, lbw, {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=fColor, lbType="center"})
            end
            return cell
     elseif fn=="ccTouchBegan" then
         self.isMoved=false
         return true
     elseif fn=="ccTouchMoved" then
         self.isMoved=true
     elseif fn=="ccTouchEnded"  then
         
     end
end

function acLoggingBuildInfoPanel:getBuildInfoByLevel(bvo)
    local bcfg = acLoggingVoApi:getCfg2().bucketList
    local blv = acLoggingVoApi:getAcVo().bk[1]
    local tb = {}
    tb[1] = {
        {getlocal("acLogging_build1_info1"), 50, G_getLS(20,16), G_ColorWhite, 50}, --等级
        {getlocal("acLogging_build1_info2"), 280, G_getLS(20,16), G_ColorWhite, 200}, --生产速度
        {getlocal("acLogging_build1_info3"), 520, G_getLS(20,16), G_ColorWhite, 200}, --生产概率
    }
    for k,v in pairs(bcfg) do
        local fColor = v.lv==blv and G_ColorEquipGreen or G_ColorWhite
        table.insert(tb, {
            {v.lv, 50, 20, fColor, 50},
            {getlocal("acLogging_make_speed", {FormatItem(v.c)[1].num}), 280, 20, fColor, 200},
            {(v.er*100).."%", 520, 20, fColor, 100},
        })
    end
    return tb
end

function acLoggingBuildInfoPanel:addLvInfo()
    local infoTb = self.lvInfoTv[1]
    for k,v in pairs(infoTb) do
        local str, sx, fsize, fColor, lbw = v[1], v[2], v[3], v[4], v[5]
        G_addWrapLb(self.bkgSp, ccp(sx, G_getH(self.bkgSp)-90), str, fsize, lbw, {anchorCcp=ccp(0.5,0.5), childNum=3, fColor=fColor, lbType="center"})
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(self.bkgSp), G_getH(self.bkgSp)-136),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(0,30)
    self.bkgSp:addChild(self.tv,3)
    self.tv:setMaxDisToBottomOrTop(60)
    -- local blv = acLoggingVoApi:getAcVo().bk[1]
    -- if blv>6 then
    --     self.tv:openByCellIndex(math.max(1, blv-5),34)
    -- end
end

function acLoggingBuildInfoPanel:tick()
end

function acLoggingBuildInfoPanel:updateUI()
end

function acLoggingBuildInfoPanel:dispose()
    
end



