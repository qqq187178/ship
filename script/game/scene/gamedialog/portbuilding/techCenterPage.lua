techCenterPage={}

function techCenterPage:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    self.tickState=nil
    self.oldHelpState=nil
	return nc
end

function techCenterPage:init(layerNum,type,updateUI)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
    self.type=type
    self.updateUI=updateUI

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW-80, 160),nil)--4是上下间隔
    -- self.tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    self.tv:setPosition(ccp(40,10))
    self.bgLayer:addChild(self.tv,2)
    -- self.tv:setMaxDisToBottomOrTop(80)
	
	return self.bgLayer
end

function techCenterPage:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW-80, 160)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bkgSp=G_addScale9Sp(cell, ccp(0,0), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(G_SW-80,160), {anchorCcp=ccp(0,0), chilNum=1} )
        local mBkg2=G_addSp(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
        
        local techVo,techVoTb=technologyVoApi:getCurLvTech()
        if self.type==1 then
            G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("newUI_speed_lb16"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
            self.tickState=techVo
            if techVo==nil then
                self.progress=nil
                self.proLb=nil
                G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5-10), getlocal("newUI_speed_lb17"), G_getLS(22,20), {anchorCcp=ccp(0.5,0.5)})
            else
                self:initInfo(bkgSp, techVo)
            end
        else
            G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("newUI_speed_lb20"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
            self.tickState=#techVoTb
            if #techVoTb<1 then
                G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5-10), getlocal("newUI_speed_lb17"), G_getLS(22,20), {anchorCcp=ccp(0.5,0.5)})
            else
                self:initList(bkgSp, techVoTb)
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

function techCenterPage:initInfo(bkgSp, techVo)
    local tcfg=techCfg[tonumber(techVo.id)]
    local isLeft=tonumber(techCfg[techVo.id].baseType)>200
    G_addSp(bkgSp, ccp(68,G_getH(bkgSp)/2), isLeft==true and "tech_bkg_blue.png" or "tech_bkg_red.png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.8})
    local icon=G_addSp(bkgSp, ccp(68,G_getH(bkgSp)/2), tcfg.icon, {anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.8})

    local curLv=techVo.level
    -- if techVo.status~=0 then
    --     curLv=curLv+1
    -- end
    local sx,sy=20,16
    local lvLb1=G_addLb(bkgSp, ccp(sx, sy), G_LV()..curLv, G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3})
    local arrowSp=G_addSp(bkgSp, ccp(sx+G_getW(lvLb1)+6,sy), "newUI_tech_arrow.png", {anchorCcp=ccp(0,0.5), childNum=3})
    local lvLb2=G_addLb(bkgSp, ccp(G_getPx(arrowSp)+G_getW(arrowSp)+6, sy), G_LV()..(curLv+1), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=3, fColor=G_ColorEquipGreen})

    local nameLb=G_addWrapLb(bkgSp, ccp(134, 110), getlocal(tcfg.name), G_getLS(20,16), 260,{anchorCcp=ccp(0,0.5),lbType="left",fColor=G_ColorBlue})

    local leftTime=technologyVoApi:leftTime(techVo.id) or 0
    local upgradeInfo,infos=technologyVoApi:getUpgradeInfo(techVo)
    local btnLbY=50
    local progressPosX = 260
    AddProgramTimer(bkgSp,ccp(progressPosX,btnLbY),11,22,"","newUI_proBkg.png","newUI_pro.png",33)
    self.progress = tolua.cast(bkgSp:getChildByTag(11),"CCProgressTimer")
    self.progress:setPercentage((1-leftTime/infos)*100)
    bkgSp:getChildByTag(33):setScaleX(0.8)
    self.progress:setScaleX(0.8)



    G_addSp(bkgSp, ccp(progressPosX-20, btnLbY+25), "newUI_timeIcon.png", {anchorCcp=ccp(1,0.5), childNum=2})    
    self.proLb=G_addLb(bkgSp, ccp(progressPosX-20, btnLbY+25), GetTimeStr(leftTime), 22, {anchorCcp=ccp(0,0.5)})

    local function callFun()
        if self.speedUpSmallDialog ~= nil then
            self.speedUpSmallDialog:close()
            self.speedUpSmallDialog = nil
        end
        eventDispatcher:dispatchEvent("techslot.speedup")
        self:tick()
    end
    
    local function cancelFun()
        technologyVoApi:cancelFun(techVo, self.layerNum, callFun)
    end
    G_addBtn(bkgSp, self.layerNum, ccp(480,68), getlocal("cancel"), "newUI_btn2.png", "newUI_btn2.png", cancelFun, {anchorCcp=ccp(0.5,0), scale=0.8})
    
    local function speedFun()
        self.speedUpSmallDialog=technologyVoApi:speedFun(techVo, callFun, self.layerNum)
    end

    local function freeFun()
        technologyVoApi:freeAccHandler(techVo, self.layerNum, callFun)
    end

    local function helpFun()
        technologyVoApi:seekHelpHandler(techVo, self.layerNum, callFun)
    end
    
    self.isFreeBtn=false
    local isFree=false
    if base.fs==1 and techVo.status==1 then
        local leftTime=technologyVoApi:leftTime(techVo.id)
        if leftTime<=playerVoApi:getFreeTime() then
            isFree=true
            self.isFreeBtn=true
            G_addBtn(bkgSp, self.layerNum, ccp(480,15), getlocal("daily_lotto_tip_2"), "newUI_btn3.png", "newUI_btn3.png", freeFun, {anchorCcp=ccp(0.5,0), scale=0.8})
        end
    end
    if base.allianceHelpSwitch==1 then
        local techSlotVo=technologySlotVoApi:getSlotByTid(techVo.id)
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if selfAlliance and techVo.status==1 and techSlotVo and techSlotVo.hid==nil and isFree==false then
            isFree=true
            G_addBtn(bkgSp, self.layerNum, ccp(480,15), getlocal("newUI_speed_lb21"), "newUI_btn1.png", "newUI_btn1.png", helpFun, {anchorCcp=ccp(0.5,0), scale=0.8})
        end
    end
    if isFree==false then
        G_addBtn(bkgSp, self.layerNum, ccp(480,15), getlocal("aiTroops_lb14"), "newUI_btn1.png", "newUI_btn1.png", speedFun, {anchorCcp=ccp(0.5,0), scale=0.8})
    end
end

function techCenterPage:initList(bkgSp, techVoTb)
    local function cancelFun(a,b,tag)
        local function delFun()
            technologyVoApi:cancelFun(techVoTb[tag])
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),delFun,getlocal("dialog_title_prompt"),getlocal("tech_list_del_tips"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    
    local function callFun()
        eventDispatcher:dispatchEvent("techslot.speedup")
        self:tick()
    end
    local function speedFun(a,b,tag)
        technologyVoApi:speedFun(techVoTb[tag], callFun, self.layerNum, true)
    end
    
    for k,v in pairs(techVoTb) do
        local techVo=v
        local sx=50+(k-1)*90
        local tcfg=techCfg[tonumber(techVo.id)]
        local isLeft=tonumber(techCfg[techVo.id].baseType)>200
        G_addSp(bkgSp, ccp(sx,G_getH(bkgSp)/2-10), isLeft==true and "tech_bkg_blue.png" or "tech_bkg_red.png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.6})
        local icon=G_addSp(bkgSp, ccp(sx,G_getH(bkgSp)/2-10), tcfg.icon, {anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.6})
        local cancelSp=G_addSp(icon, ccp(G_getW(icon), G_getH(icon)), "newUI_deldel.png" , {anchorCcp=ccp(1,1), tag=k, layerNum=self.layerNum, touchNum=2, callFun=cancelFun, scale=1.5})
        local speedSp=G_addSp(icon, ccp(0,0), "newUI_arrow.png" , {anchorCcp=ccp(0,0), tag=k, layerNum=self.layerNum, touchNum=2, callFun=speedFun, scale=1.5})
    end
end

function techCenterPage:tick( )
    local techVo,techVoTb=technologyVoApi:getCurLvTech()
    local oldState=nil
    if techVo then
        oldState=technologySlotVoApi:getSlotByTid(techVo.id)
    end

    if self.speedUpSmallDialog ~= nil then
        self.speedUpSmallDialog:tick()
    end

    if self.tv then
        if self.type==1 and techVo then
            local leftTime=technologyVoApi:leftTime(techVo.id) or 0
            if self.isFreeBtn==false and techVo.status==1 and base.fs==1 and leftTime and leftTime > 0 and leftTime<=playerVoApi:getFreeTime() then
                self.isFreeBtn=true
                self.tv:reloadData()

                self.techVo=techVo
                self.oldHelpState=oldState
                print("techCenterPage:tick( )")
                self.tv:reloadData()
                if self.updateUI then
                    self:updateUI()
                end
                do return end
            end 
        end
        if self.type==1 and (self.tickState~=techVo or self.oldHelpState~=oldState) then
            self.techVo=techVo
            self.oldHelpState=oldState
            print("techCenterPage:tick( )")
            self.tv:reloadData()
            if self.updateUI then
                self:updateUI()
            end
            do return end
        elseif self.type==2 and techVoTb and self.tickState~=#techVoTb then
            print("...s......", self.type, self.tickState, #techVoTb)
        
            self.tickState=#techVoTb
            print("techCenterPage:tick( )")
            self.tv:reloadData()
            do return end
        end
    end

    if techVo and self.tv and self.progress then
        local leftTime=technologyVoApi:leftTime(techVo.id) or 0
        local upgradeInfo,infos=technologyVoApi:getUpgradeInfo(techVo)
        self.progress:setPercentage((1-leftTime/infos)*100)
        self.proLb:setString(GetTimeStr(leftTime))
        if techVo.status==0 then
            print("techCenterPage:tick( )")
            self.tv:reloadData()
        end
    end
end

function techCenterPage:dispose()
    if self.speedUpSmallDialog ~= nil then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end

    self.tickState=0
	if self.tv then
       self.tv=nil
    end
end