resourceBuildDialog=commonDialog:new()

function resourceBuildDialog:new(bid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bid=bid
    self.sidx=nil

    G_ap("boatImage/newUI2/newUI_build")
    return nc
end

function resourceBuildDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:removeAllChildrenWithCleanup(true)
        self.panelLineBg=nil
    end

    local bType=homeCfg.buildingUnlock[self.bid].type

    print("build.....", self.bid, bType)

    if newGuidMgr:isNewGuiding()==true then
        self.sidx=0
        newGuidMgr:toNextAfterSelectMetal()
    end

    if bType==4 then
        self.sidx=0
        self.dataSource={4}
    else
        self.dataSource={1,2,3}
    end

    G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "new_build_bkg7.jpg", {anchorCcp=ccp(0.5,1), childNum=1})

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-290),nil)
    self.bgLayer:setTouchPriority(-41)
    self.tv:setTableViewTouchPriority(-43)
    self.tv:setPosition(ccp(0,5))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
end

function resourceBuildDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return #self.dataSource
  elseif fn=="tableCellSizeForIndex" then
        if self.sidx==idx then
            return CCSizeMake(G_SW,130+360)
        else
            return CCSizeMake(G_SW,130)
        end
  elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local addH=360
        local cellH=self.sidx==idx and 130+addH or 130
        local bkgH=126
        local bType=self.dataSource[idx+1]
        local bcfg=buildingCfg[bType]
        local buildPic=buildingVoApi:getBuildPic(bType)
        local buildName=getlocal(bcfg.buildName)
        -- local totalTime=tonumber(Split(bcfg.timeConsumeArray,",")[1])

        local function clkFun(a,b,tag)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if self.sidx==tag then
                    self.sidx=nil
                else
                    self.sidx=tag
                end
                self.tv:reloadData()
            end
        end
        local bkg=G_addScale9Sp(cell, ccp(10, cellH), "new_build_bkg3.png", CCRect(20, 20, 1, 1), CCSizeMake(G_SW-20, bkgH), {anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=clkFun, tag=idx, touchNum=2} )

        local lbSx=135
        local buildSp=G_addSp(bkg, ccp(100,bkgH*0.5), buildPic, {anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.6})
        local nameLb=G_addLb(bkg, ccp(lbSx, bkgH-35), buildName, 20, {anchorCcp=ccp(0,0.5)})
        local timeSp=G_addSp(bkg, ccp(G_getPx(nameLb)+G_getW(nameLb)+60, bkgH-35), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=2, scale=0.8})    
        local timeLb=G_addLb(bkg, ccp(G_getPx(timeSp)+G_getW(timeSp)-10, bkgH-35), "0s", 20, {anchorCcp=ccp(0,0.5), tag=666})

        local buildTb = buildingVoApi:getBuildingVoHaveByBtype(bType)
        if buildTb and type(buildTb) == "table" then
            local buildNum = SizeOfTable(buildTb)
            G_addLb(bkg, ccp(lbSx, bkgH-65), getlocal("alreadyConstructed",{buildNum}), 20, {anchorCcp=ccp(0,0.5), tag=666})
        end

        local num1=Split(bcfg.capacity,",")[1]
        local num2=Split(bcfg.produceSpeed,",")[1]
        local descStr=getlocal("newUI_speed_lb32", {num2, num1})
        G_addWrapLb(bkg, ccp(lbSx, bkgH-100), descStr, G_getLS(20,16), 500, {anchorCcp=ccp(0,0.5), fColor=G_ColorBlue})

        local btnPic=self.sidx==idx and "newUI_min1.png" or "newUI_plus1.png"
        G_addSp(bkg, ccp(560, bkgH-50), btnPic, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=clkFun, tag=idx})    

        -- local buffData = G_findBuffData("b1")
        -- if buffData then
        --     self.showBuff=true
        --     local oldX=tmLb:getPositionX()
        --     local oldY=tmLb:getPositionY()
        --     tmLb:setPosition(oldX, oldY+5)
        --     newTime=itmeNum/(1+buffData.rate)
        --     G_addSp(headerSprie, ccp(oldX, oldY+5), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=tmLb:getContentSize().width/4})
        --     G_addLb(headerSprie, ccp(oldX, oldY-20), GetTimeStr(newTime), G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
        -- end

        if self.sidx~=idx then
          do return cell end
        end
        local titleBkg=G_addSp(cell, ccp(G_SW*0.5, cellH-bkgH), "newUI_line2.png", {anchorCcp=ccp(0.5,1)})
        G_addSp(titleBkg, ccp(G_getW(titleBkg)*0.5, G_getH(titleBkg)*0.5), "newUI_line3.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(titleBkg, ccp(G_getW(titleBkg)*0.5, G_getH(titleBkg)*0.5), getlocal("newUI_tankFactory_lb1"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
        
        local resPanelBkg=G_addScale9Sp(cell, ccp(5,cellH-bkgH-35), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(G_SW-10,addH-100), {anchorCcp=ccp(0,1), chilNum=2, opacity=0} )
        require "luascript/script/componet/upgradeRequire2"
        local bvo={id=self.bid, type=bType, level=0}
        local resPanel=upgradeRequire2:new()
        resPanel:hideCellBkg()
        resPanel:create_build(resPanelBkg, bvo, self.layerNum+1)

        local function buildFun(tag)

            newGuidMgr:toNextAfterBuildMetal()
            
            local function serverUpgrade(fn,data)
                if base:checkServerData(data)==true then
                    if buildingVoApi:upgrade(self.bid, bType) then
                        buildingVoApi:refreshChapterTask(self.bid, nil, bType)
                        self:close()
                        local bCfg = homeCfg.buildingUnlock[self.bid]
                        if bCfg and bCfg.pos then
                          local scale = portScene.sceneSp:getScale()
                          local x = G_VisibleSize.width/2-bCfg.pos[1]*scale
                          local y = G_VisibleSize.height/2-bCfg.pos[2]*scale
                          portScene:focus(x,y)
                        end                                          
                    end
                end
            end
            local checkResult=buildingVoApi:checkUpgradeBeforeSendServer(self.bid,bType)
            if(checkResult==0)then
                socketHelper:upgradeBuild(self.bid,bType,serverUpgrade)
            end
        end
            
        G_addBtn(cell, self.layerNum, ccp(G_SW*0.5, 25), getlocal("build"), "newUI_btn1.png", "newUI_btn1.png", buildFun, {anchorCcp=ccp(0.5,0), touchNum=2})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    
    elseif fn=="ccScrollEnable" then
    if newGuidMgr:isNewGuiding()==true then
         return 0
    else
         return 1
    end
    end
end

function resourceBuildDialog:dispose()
    G_rp("boatImage/newUI2/newUI_build")

    self.layerNum=nil
    self.bgLayer=nil
end



