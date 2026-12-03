-- 战争飞艇
warAirShipStrengTab3={}

function warAirShipStrengTab3:new(curShipInfo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerNum=nil
    nc.dragSp=nil

    nc.dragBkg=nil
    nc.dragId=nil
    nc.touch=nil
    nc.touchRect=nil
    nc.moveState=-1 --  -1没有移动是点击 0正常 1没有位置放 2超框移除
    nc.curShipInfo=curShipInfo
    nc.canTouch=true

    G_ap("public/warAirShip/warAirShip_hx", 1, true)
    G_ap("public/warAirShip/warAirShipIconBig", 1, true)
    return nc
end

function warAirShipStrengTab3:dispose()
    G_rp("public/warAirShip/warAirShip_hx", 1)
    G_rp("public/warAirShip/warAirShipIconBig", 1)
end

function warAirShipStrengTab3:setCanTouch(canTouch)
    self.canTouch=canTouch
end

function warAirShipStrengTab3:init(layerNum, refreshFun)
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()
    self.refreshFun=refreshFun

    self:initTableView()
    
    return self.bgLayer
end

function warAirShipStrengTab3:initTableView()
    G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "warAirShip_techBkg.jpg", {anchorCcp=ccp(0.5,1)})
    self:initDragCell()
    self:initDragList()

    -- 引导下一步
    if (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==134)then
        otherGuideMgr:toNextStep(135)
    end
end

function warAirShipStrengTab3:initDragList()
    local titleSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, 360), "warAirShip_titleBkg.png", {anchorCcp=ccp(0.5,0)})
    G_addLb(titleSp, ccp(G_getW(titleSp)*0.5, G_getH(titleSp)*0.5), getlocal("warAirShip_streng_gzxg"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer, ccp(G_SW*0.5, 100), "warAirShip_tech_sxBkg.png", {anchorCcp=ccp(0.5,0)})

    -- local function showInfo()
    --     require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipTab3ListPanel"
    --     local td = warAirShipTab3ListPanel:new()
    --     local params = {layerNum = self.layerNum+1, titleStr = getlocal("warAirShip_wqtj"), width = 540, height = 600}
    --     td:init(params)
    -- end
    -- G_addSp(titleSp, ccp(610, G_getH(titleSp)*0.5), "new_info_btn.png", {anchorCcp=ccp(0.5,0.5), scale=0.88, layerNum=self.layerNum, callFun=showInfo})

    local function leftFun()
        print("left")
    end
    local leftSp=G_addSp(self.bgLayer, ccp(30, 230), "newUI_arrow_left.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=2, callFun=leftFun})

    local function rightFun()
        print("right")
    end
    local rightSp=G_addSp(self.bgLayer, ccp(G_SW-30, 230), "newUI_arrow_right.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=2, callFun=rightFun})

    self.tvSy=100
    local function tvCallBack(...)
        return self:buildDragListEventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.dragListTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_SW-100, 260),nil)--4是上下间隔
    self.dragListTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.dragListTv:setPosition(ccp(50,self.tvSy))
    self.bgLayer:addChild(self.dragListTv,2)
end

function warAirShipStrengTab3:buildDragListEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tb=warAirShipVoApi:getWeaponsTb()
        local len=0
        for k,v in pairs(tb) do
            len=len+1
        end
        local sw=math.ceil(len/2)*110
        return  CCSizeMake(sw, 260)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local dragListTb={}
        local cellW=100
        local dragTb=warAirShipVoApi:getWeaponsTb_sort()
        local sidx=0
        for s,v in pairs(dragTb) do
            local k=v.sid
            sidx=sidx+1
            local sx=(math.ceil(sidx/2)-1)*(cellW+5)
            local sy=30+sidx%2*(cellW+2)

            local owerType=warAirShipStrengApi:getHXState(k)

            local function showInfo(a,b,tag)
                local tid="s"..tag
                local function addFun(clkType, canAdd)
                    local function initDataFun(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                            warAirShipVoApi:initData(sData.data.userairship)
                            
                            self:refreshPage()
                        end
                    end
                    if clkType=="add" and canAdd==true then
                        local cfg=warAirShipVoApi:getInfoByShipId(self.curShipInfo.sid).dragTb[tid]
                        socketHelper:airship_useweapon(self.curShipInfo.sid, tid, cfg.x, cfg.y, initDataFun)
                        -- 引导下一步
                        if (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==136)then
                            otherGuideMgr:toNextStep(137)
                        end
                    elseif clkType=="levelup" then
                        self:refreshPage()
                    end
                end
                if self.dragListTv:getScrollEnable()==true and self.dragListTv:getIsScrolled()==false then
                    local btnType = owerType==nil and "add" or "levelup"

                    warAirShipVoApi:showHXLvInfo(self.layerNum, tid, self.curShipInfo.sid, addFun, btnType)

                    -- 引导下一步
                    if (otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==135)then
                        otherGuideMgr:toNextStep(136)
                    end
                end
            end
            local drawSp=G_addSp(cell, ccp(sx,sy), G_iconBkg_new_tb[v.quality], {anchorCcp=ccp(0,0), layerNum=self.layerNum, touchNum=4, callFun=showInfo, tag=tonumber(RemoveFirstChar(k))})
            local iconSp=G_addSp(drawSp, ccp(G_getW(drawSp)*0.5, G_getH(drawSp)*0.5), warAirShipStrengApi:getHxIconPic(v.sid), {anchorCcp=ccp(0.5,0.5)})
            local scale=math.min(G_getW(drawSp)/G_getW(iconSp), G_getH(drawSp)/G_getH(iconSp))
            iconSp:setScale(scale)
            -- G_addLb(drawSp, ccp(0,0), k, 20, {anchorCcp=ccp(0,0)})
            if owerType then
                G_addSp(drawSp, G_getC(drawSp), "warAirShip_hx_use.png", {anchorCcp=ccp(0.5, 0.5)})
            end

            local lvBkg=G_addScale9Sp(drawSp, ccp(G_getW(drawSp),0), "ac_common_bkg.png", CCRect(1, 1, 1, 1), CCSizeMake(60,25), {anchorCcp=ccp(1,0), opacity=180} )
            local lvNum=warAirShipVoApi:getWeaponsLvById(v.sid)
            G_addLb(lvBkg, G_getC(lvBkg), G_LV()..lvNum, 18, {anchorCcp=ccp(0.5,0.5)})
            
            -- local picStr="warAirShip_hx_w"..v.space[1].."h"..v.space[2]..".png"
            -- G_addSp(drawSp, ccp(3, G_getH(drawSp)-3), picStr, {anchorCcp=ccp(0,1)})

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

function warAirShipStrengTab3:initDragCell()
    local bkgX,bkgY,bkgW,bkgH,cellW=warAirShipVoApi:getDragCellData(self.curShipInfo.sid)
    local allOpenIdTb=warAirShipHXVoApi:getAllOpenCellIdTb(self.curShipInfo.sid)
    local cellH=cellW

    self.abkg=G_addSp(self.bgLayer, ccp(G_SW*0.5, bkgY+(400-bkgH)*0.5), "warAirShip_hx_bkg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    G_addSp(self.abkg, ccp(10, 0), "warAirShip_hx_dx.png", {anchorCcp=ccp(1,0)})

    -- skill
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    local dragLayer=CCLayer:create()
    dragLayer:setPosition(bkgX, bkgY)
    dragLayer:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(dragLayer,6)
    dragLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    dragLayer:setTouchPriority(-(self.layerNum-1)*20-3)
    dragLayer:setTouchEnabled(true)
    self.dragLayer=dragLayer

    self.touchRect=CCRect(bkgX, bkgY-bkgH, bkgW, bkgH)

    self.dragBkg=G_addScale9Sp(dragLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,1)} )
    for i=1,bkgH/cellH do
        for j=1,bkgW/cellW do
            local cellId=(i-1)*(bkgW/cellW)+j
            local isLock=allOpenIdTb["o"..cellId]==nil
            local pos=ccp(j*cellW-cellW, i*cellH-cellH)
            local cellSp=G_addSp(self.dragBkg, pos, "warAirShip_hx_cellBkg_black.png", {anchorCcp=ccp(0,0)})
            if isLock==true then
                local maskSp=G_addSp(self.dragBkg, pos, "warAirShip_hx_cellBkg_red.png", {anchorCcp=ccp(0,0), childNum=2})
            end
            local spaceLb = G_addLb(self.dragBkg, ccp(pos.x + G_getW(cellSp)/2, pos.y + G_getH(cellSp)/2), cellId, 30, {anchorCcp=ccp(0.5,0.5), childNum=3})
            spaceLb:setOpacity(255*0.8)
        end
    end

    local dragTb=warAirShipVoApi:getDragTb(self.curShipInfo.sid)
    self.hasNum=0
    for k,v in pairs(dragTb) do
        self.hasNum=self.hasNum+1
        self:addDragCell(v)
    end

    local function clkFun(a,b,tag)
        print(tag)
        local tid="s"..tag
        local function initDataFun(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                warAirShipVoApi:initData(sData.data.userairship)
                
                self:refreshPage()
            end
        end
        local function removeFun(clkType)
            if clkType=="remove" then
                socketHelper:airship_unuseweapon(self.curShipInfo.sid, tid, initDataFun)
            elseif clkType=="levelup" then
                self:refreshPage()
            end
        end

        warAirShipVoApi:showHXLvInfo(self.layerNum, tid, self.curShipInfo.sid, removeFun, "remove")
    end
    local aw=G_getW(self.abkg)
    local ah=G_getH(self.abkg)
    -- for i=1,self.curShipInfo.cfg.sNumLimit do
    --     G_addSp(self.abkg, ccp(aw-48, ah-112-(i-1)*65), "warAirShip_hx_skillBkg.png", {anchorCcp=ccp(0.5,0.5), scale=0.6})
    -- end
    local idx=0
    local bgScale = 0.6
    for k,v in pairs(dragTb) do
        idx=idx+1
        local iconPos = ccp(aw-48, ah-112-(idx-1)*65)
        local bgStr = "iconBg_gray.png"
        local skillCfg = warAirShipVoApi:getCfgByPid(k)
        if skillCfg then
            bgStr = G_iconBkg_new_tb[skillCfg.quality]
        end
        local bgSp=G_addSp(self.abkg, iconPos, bgStr, {anchorCcp=ccp(0.5, 0.5), scale=bgScale})
        G_addSp(self.abkg, ccp(aw-48, ah-112-(idx-1)*65), warAirShipStrengApi:getHxIconPic(k), {anchorCcp=ccp(0.5,0.5), scale=bgScale, layerNum=self.layerNum, touchNum=4, callFun=clkFun, tag=tonumber(RemoveFirstChar(k))})
    end
end

function warAirShipStrengTab3:addDragCell(dragData, isShow)
    local cellW=warAirShipVoApi:getDragCellW()
    local cellH=cellW
    local cw=dragData.space[1]*cellW
    local ch=dragData.space[2]*cellW
    local pos=ccp(dragData.x*cellW, dragData.y*cellH)
    if isShow then
        pos.x=pos.x-cw*0.5
        pos.y=pos.y-ch*0.5
    end
    local drawSp=G_addScale9Sp(self.dragBkg, pos, "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(cw, ch), {anchorCcp=ccp(0,0), opacity=0, tag=dragData.index, childNum=4} )
    G_addScale9Sp(drawSp, ccp(0,0), "warAirShip_hx_cellBkg_red.png", CCRect(9, 9, 2, 2), CCSizeMake(cw, ch), {anchorCcp=ccp(0,0), tag=166, opacity=180} )
    G_addScale9Sp(drawSp, ccp(0,0), "warAirShip_hx_cellBkg_green.png", CCRect(9, 9, 2, 2), CCSizeMake(cw, ch), {anchorCcp=ccp(0,0), tag=188, opacity=180} )
    G_addSp(drawSp, ccp(G_getW(drawSp)*0.5, G_getH(drawSp)*0.5), "warAirShip_hx_icon_big_"..dragData.sid..".png", {anchorCcp=ccp(0.5,0.5)})
    local lvBkg=G_addScale9Sp(drawSp, ccp(cw,0), "ac_common_bkg.png", CCRect(1, 1, 1, 1), CCSizeMake(60,25), {anchorCcp=ccp(1,0), opacity=180} )
    local lvNum=warAirShipVoApi:getWeaponsLvById(dragData.sid)
    G_addLb(lvBkg, G_getC(lvBkg), G_LV()..lvNum, 18, {anchorCcp=ccp(0.5,0.5)})
    
    return drawSp
end

function warAirShipStrengTab3:getDragSp(x, y)
    local dragId,dragInfo=warAirShipVoApi:getDragInfo(x,y,self.curShipInfo.sid)
    local dragSp
    if dragInfo then
        dragSp=tolua.cast(self.dragBkg:getChildByTag(dragInfo.index),"CCSprite")
    end
    return dragId,dragSp
end

function warAirShipStrengTab3:touchEvent(fn,x,y,touch)
    if self.canTouch==false then
        do return end
    end
    if fn=="began" then
        if self.touch~=nil then -- or self.touchRect:containsPoint(ccp(x,y))==false
            return 0
        end

        if self.hasNum>=self.curShipInfo.cfg.sNumLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_streng_hx_noSpace"),28)
            do return end
        end

        local dragId,tIcon = self:getDragSp(x,y)

        if tIcon==nil or dragId==nil then
            return 0
        end

        self.touchedIcon=tIcon
        self.dragBkg:reorderChild(self.touchedIcon,90)
        self.dragId=dragId

        self.touch=touch
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        
        return 1
    elseif fn=="moved" then
        local cellW=warAirShipVoApi:getDragCellW()

        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.firstOldPos)
        moveDisPos.x=math.floor(moveDisPos.x/cellW+0.5)*cellW
        moveDisPos.y=math.floor(moveDisPos.y/cellW+0.5)*cellW

        if moveDisPos.x==0 and moveDisPos.y==0 then
            do return end
        end

        local tmpPos=ccpAdd(ccp(self.touchedIcon:getPosition()),ccp(moveDisPos.x,moveDisPos.y))

        self.touchedIcon:setPosition(tmpPos)
        self.firstOldPos=ccpAdd(self.firstOldPos, ccp(moveDisPos.x,moveDisPos.y))

        
        local spRect=warAirShipVoApi:moveDragSp(self.dragId, moveDisPos.x, moveDisPos.y, self.curShipInfo.sid)

        if warAirShipVoApi:canDown(self.touchRect, spRect, self.dragId, self.curShipInfo.sid)==true then
            self.moveState=0 --  能放下
            -- self.touchedIcon:setOpacity(255)
            tolua.cast(self.touchedIcon:getChildByTag(166),"CCScale9Sprite"):setVisible(false)
            tolua.cast(self.touchedIcon:getChildByTag(188),"CCScale9Sprite"):setVisible(true)
        else
            self.moveState=1 -- 不能放下
            tolua.cast(self.touchedIcon:getChildByTag(188),"CCScale9Sprite"):setVisible(false)
            tolua.cast(self.touchedIcon:getChildByTag(166),"CCScale9Sprite"):setVisible(true)
        end
        print("move......", self.moveState)

    elseif fn=="ended" then
        print("ended......", self.moveState)

        if self.moveState==-1 then
            print("todo click")
        else
            if self.moveState==0 then
                local function initDataFun(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                        warAirShipVoApi:initData(sData.data.userairship)
                        
                        self:refreshPage()
                    end
                end
                local cfg=warAirShipVoApi:getInfoByShipId(self.curShipInfo.sid).dragTb[self.dragId]
                socketHelper:airship_useweapon(self.curShipInfo.sid, self.dragId, cfg.x, cfg.y, initDataFun)
            else
                self:refreshPage()
            end

            -- self.dragBkg:reorderChild(self.touchedIcon,5)
        end

        self.touch=nil
        self.dragId=nil
        self.touchedIcon=nil
        self.moveState=-1
    end
end

function warAirShipStrengTab3:refreshPage(curPage)
    curPage=curPage or self.curPage
    if curPage then
        self.curPage=curPage
        self.curShipInfo=warAirShipStrengApi:getInfoById("a"..curPage)
    end
    self.refreshFun()

    warAirShipVoApi:resetDragTb(self.curShipInfo.sid)

    warAirShipVoApi:resetDragMap(self.curShipInfo.sid)

    if self.dragListTv then
        local recordPoint=self.dragListTv:getRecordPoint()
        self.dragListTv:reloadData()
        self.dragListTv:recoverToRecordPoint(recordPoint)
    end
    
    if self.abkg then
        self.abkg:removeFromParentAndCleanup(true)
        self.abkg=nil
    end

    if self.dragLayer then
        self.dragLayer:removeFromParentAndCleanup(true)
        self.dragLayer=nil
    end
    self:initDragCell()

    if self.bkgSp then
        self.bkgSp:removeFromParentAndCleanup(true)
        self.bkgSp=nil
    end
    if warAirShipVoApi:getInfoByShipId(self.curShipInfo.sid).noHas then
        self.bkgSp=G_addScale9Sp(self.bgLayer, ccp(0, 100), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW, 306), {anchorCcp=ccp(0,0), childNum=20, layerNum=self.layerNum, opacity=200, touchNum=10, callFun=function()end} )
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
    end

    eventDispatcher:dispatchEvent("airship.refresh.qd")
end

function warAirShipStrengTab3:tick()
end



