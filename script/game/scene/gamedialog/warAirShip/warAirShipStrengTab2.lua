-- 战争飞艇
warAirShipStrengTab2={}

function warAirShipStrengTab2:new(curShipInfo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerNum=nil
    nc.curShipInfo=curShipInfo

    return nc
end

function warAirShipStrengTab2:init(parent, layerNum, refreshFun)
    self.layerNum=layerNum
    self.parent=parent
    self.bgLayer=CCLayer:create()
    self.refreshFun=refreshFun
    self:initTableView()
    
    return self.bgLayer
end

function warAirShipStrengTab2:initTableView()
    local bkg1=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "warAirShip_techBkg.jpg", {anchorCcp=ccp(0.5,1)})
    
    self:initSkillTree()
    self:initSx()
end

function warAirShipStrengTab2:initSkillTree()
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH-180-150),nil)--4是上下间隔
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,150))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(80)
end

function warAirShipStrengTab2:initSx()
    local function clkFun()
        if G_getPy(self.sxBkg)==100 then
            self:hideSXPanel()
        else
            self:showSXPanel()
        end
    end
    self.sxBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, 100), "warAirShip_tech_sxBkg.png", {anchorCcp=ccp(0.5,0), childNum=8, layerNum=self.layerNum, touchNum=4})
    local bkgW=G_getW(self.sxBkg)
    local bkgH=G_getH(self.sxBkg)
    local titleBkg=G_addSp(self.sxBkg, ccp(bkgW*0.5, bkgH), "warAirShip_tech_top.png", {anchorCcp=ccp(0.5,0)})
    self.arrowSp=G_addSp(titleBkg, ccp(G_getW(titleBkg)*0.5, G_getH(titleBkg)*0.5), "warAirShip_tech_arrow.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=5, callFun=clkFun})
    self.arrowSp:setRotation(180)

    self.sxLb=G_addLb(self.sxBkg, ccp(bkgW*0.5, bkgH-35), getlocal("warAirShip_tech_jcsx"), 22, {anchorCcp=ccp(0.5,0.5)})

    -- sx
    self.sxStrTb,self.defStrTb,self.totalH,self.sxStrTb3=warAirShipStrengApi:getTechSXTb(self.curShipInfo.techTreeCfg, self.curShipInfo.sid)
    local function tvCallBack(...)
        return self:eventHandler_tech(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.techTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,180),nil)
    self.techTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.techTv:setPosition(ccp(0,10))
    self.sxBkg:addChild(self.techTv,2)
    self.techTv:setMaxDisToBottomOrTop(80)

end

function warAirShipStrengTab2:eventHandler_tech(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, self.totalH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local sxStrTb,defStrTb,totalH,sxStrTb3=self.sxStrTb,self.defStrTb,self.totalH,self.sxStrTb3
    
        local cellH=self.totalH
        local sy=cellH
        local addX=G_getLS(50, 0)
        local fontSize = G_getLS(20, 14)
        for i=1,#sxStrTb,2 do
            local mix=math.ceil(i/2)
            sy=cellH-32*mix+10
            -- G_addLb(cell, ccp(20+addX, sy), sxStrTb[i], 20, {anchorCcp=ccp(0,0.5)})
            -- if sxStrTb[i+1] then
            --     G_addLb(cell, ccp(320+addX, sy), sxStrTb[i+1], 20, {anchorCcp=ccp(0,0.5)})
            -- end

            local nameLb1 = G_addLb(cell, ccp(20+addX, sy), sxStrTb3[i].name, fontSize, {anchorCcp=ccp(0,0.5)})
            local valueLb1 = G_addLb(cell, ccp(nameLb1:getPositionX()+G_getW(nameLb1) + 5, sy), sxStrTb3[i].value, fontSize, {anchorCcp=ccp(0,0.5), fColor=G_ColorGreenNew})
            if sxStrTb3[i+1] then
                local nameLb2 = G_addLb(cell, ccp(320+addX, sy), sxStrTb3[i+1].name, fontSize, {anchorCcp=ccp(0,0.5)})
                local valueLb2 = G_addLb(cell, ccp(nameLb2:getPositionX()+G_getW(nameLb2) + 5, sy), sxStrTb3[i+1].value, fontSize, {anchorCcp=ccp(0,0.5), fColor=G_ColorGreenNew})
            end
        end

        local len=math.ceil(#sxStrTb/2)
        sy=sy - 26
        for k,v in pairs(defStrTb) do
            local lb = G_addWrapLb(cell, ccp(G_SW*0.5, sy), v, fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
            sy=sy - G_getH(lb) - 10
        end

        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function warAirShipStrengTab2:showSXPanel()
    self.sxBkg:setPositionY(100)
    self.arrowSp:setRotation(180)
end

function warAirShipStrengTab2:hideSXPanel()
    self.sxBkg:setPositionY(100-G_getH(self.sxBkg))
    self.arrowSp:setRotation(0)
end

function warAirShipStrengTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, self.curShipInfo.treeTotalH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local info=self.curShipInfo
        local cellH=info.treeTotalH
        local lieNum=self.curShipInfo.treeLieNum

        local function skillFun(a,b,tag)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                local function callFun()
                    self:refreshPage(nil, true)
                end
                warAirShipVoApi:showSkillTrePanel(self, self.layerNum, info, "t"..tag, callFun)
            end
        end
        for k,v in pairs(info.techTreeCfg) do
            local techLv=warAirShipStrengApi:getTechLv(info.sid, v.tid) or 0
            local sx,sy=warAirShipStrengApi:getTreeCellPos(v.treeCell, info)
            local addStr=techLv>=v.maxLv and "_green" or ""
            local bkgPic=v.techType==1 and "warAirShip_hxBkg"..addStr..".png" or "warAirShip_tech_skillBkg"..addStr..".png"
            local hxBkg=G_addSp(cell, ccp(sx, sy), bkgPic, {anchorCcp=ccp(0.5,0.5), childNum=100, layerNum=self.layerNum, touchNum=2, callFun=skillFun, tag=RemoveFirstChar(v.tid)})
            G_addSp(hxBkg, ccp(G_getW(hxBkg)*0.5, G_getH(hxBkg)*0.5), v.icon, {anchorCcp=ccp(0.5,0.5), scale=0.8})

            if self.curPage then
                if G_getCache("warAirShipNewSkill"..self.curPage)=="1" then
                elseif v.spEffect and v.spEffect[1]==5 then
                    G_addSp(hxBkg, ccp(G_getW(hxBkg)*0.5+30, G_getH(hxBkg)*0.5+30), "airship_tech_new.png", {anchorCcp=ccp(0.5,0.5), childNum=7})
                end
            end

            local isOk=warAirShipStrengApi:techIsUnLock(info.sid, info.quality, v)
            if isOk==false then
                local bkgPic=v.techType==1 and "warAirShip_hxBkg2.png" or "warAirShip_tech_skillBkg2.png"
                G_addSp(hxBkg, ccp(G_getW(hxBkg)*0.5, G_getH(hxBkg)*0.5), bkgPic, {anchorCcp=ccp(0.5,0.5), opacity=180})
                G_addSp(hxBkg, ccp(G_getW(hxBkg)*0.5, G_getH(hxBkg)*0.5), "warAirShip_gm.png", {anchorCcp=ccp(0.5,0.5)})
            else
                local numBkg=G_addSp(hxBkg, ccp(G_getW(hxBkg)*0.5, 0), "warAirShip_lvBkg.png", {anchorCcp=ccp(0.5,0)})
                G_addLb(numBkg, ccp(G_getW(numBkg)*0.5, G_getH(numBkg)*0.5), techLv.."/"..v.maxLv, 20, {anchorCcp=ccp(0.5,0.5)})
            end

            -- line
            if v.preTid then
                for m,n in pairs(v.preTid) do
                    local cellIdx=info.techTreeCfg[n].treeCell
                    local tx,ty=warAirShipStrengApi:getTreeCellPos(cellIdx, info)

                    local preCfg=info.techTreeCfg[n]
                    local preTechLv=warAirShipStrengApi:getTechLv(info.sid, n) or 0
                    local pic= "warAirShip_techLine1.png"
                    if preCfg.preTidLv and preTechLv>=v.preTidLv[m] then
                        pic= "warAirShip_techLine2.png"
                    end
                    local lineSp=G_addSp(cell, ccp(sx, sy), pic, {anchorCcp=ccp(0.5,0)})

                    local rotation,disNum=getR(ccp(sx,sy), ccp(tx,ty))
                    lineSp:setRotation(rotation)
                    lineSp:setScaleY(disNum/G_getH(lineSp))

                end
            end            
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function warAirShipStrengTab2:refreshPage(curPage, isKeep)
    curPage=curPage or self.curPage
    if curPage then
        self.curPage=curPage
        self.curShipInfo=warAirShipStrengApi:getInfoById("a"..curPage)
    end
    self.refreshFun()
    if self.tv and isKeep then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    else
        self.tv:reloadData()
    end

    if self.bkgSp then
        self.bkgSp:removeFromParentAndCleanup(true)
        self.bkgSp=nil
    end

    if warAirShipVoApi:getInfoByShipId(self.curShipInfo.sid).noHas then
        if self.sxLb then
            self.sxLb:setVisible(false)
        end
        self.bkgSp=G_addScale9Sp(self.sxBkg, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 266), {anchorCcp=ccp(0,0), childNum=20, layerNum=self.layerNum, touchNum=10, callFun=function()end} )
        G_addWrapLb(self.bkgSp, ccp(10, 180), getlocal("warAirShip_streng_hx_noHas"), G_getLS(25,20), 620,{anchorCcp=ccp(0,0),lbType="center",fColor=G_ColorRed})

        local function hcFun()
            local function initDataFun(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                    warAirShipVoApi:initData(sData.data.userairship)
                    self:refreshPage(self.curPage)
                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_store_hc_success"),30)
                    warAirShipVoApi:showHCSuccessDialog(self.curShipInfo.sid)
                end
            end
            socketHelper:airship_coma(self.curShipInfo.sid, initDataFun)
        end
        local function gotoFun()
            self.refreshFun(true)
            warAirShipVoApi:showGetDialog(self.layerNum)
        end

        local item=warAirShipStrengApi:getItemByPid(self.curShipInfo.cfg.composeFid)
        local needNum=airshipCfg.fragmentList[self.curShipInfo.cfg.composeFid].needNums

        if item.num>=needNum then
            G_addBtn(self.bkgSp, self.layerNum, ccp(G_SW*0.5,35), getlocal("heroMiniSter_lb38"), "newUI_btn1.png","newUI_btn1.png", hcFun, {anchorCcp=ccp(0.5,0), touchNum=12})
        else
            G_addBtn(self.bkgSp, self.layerNum, ccp(G_SW*0.5,35), getlocal("warAirShip_streng_gotoGet"), "newUI_btn1.png","newUI_btn1.png", gotoFun, {anchorCcp=ccp(0.5,0), touchNum=12})
        end

        G_addItem(self.bkgSp, self.layerNum, ccp(G_SW*0.5-35, 130), 50, item, {anchorCcp=ccp(0.5,0.5),isShowNum=false, isNoBg=true})
        G_addLb(self.bkgSp, ccp(G_SW*0.5-8, 130), FormatNumber(item.num).."/"..FormatNumber(needNum), 20, {anchorCcp=ccp(0,0.5), childNum=2})

        if self.techTv then
            self.techTv:setPositionX(9999)
        end
    else
        if self.sxLb then
            self.sxLb:setVisible(true)
        end
        if self.techTv then
            self.techTv:setPositionX(0)
            self.sxStrTb,self.defStrTb,self.totalH,self.sxStrTb3=warAirShipStrengApi:getTechSXTb(self.curShipInfo.techTreeCfg, self.curShipInfo.sid)
            self.techTv:reloadData()
        end
    end
end

function warAirShipStrengTab2:tick()
end

function warAirShipStrengTab2:dispose()
end