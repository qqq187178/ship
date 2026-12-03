techCenterTab2={}

function techCenterTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.isLeft=true
    
  return nc
end

function techCenterTab2:init(layerNum, gotoTab1)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.gotoTab1=gotoTab1

    if littleHelperGuide and littleHelperGuide.isGuiding then
        littleHelperGuide:toNextStep()
    end

    G_ap("boatImage/newUI2/newUI_techEff", 1)
    self:initTableView()
    return self.bgLayer
end

function techCenterTab2:initTableView()
    local function speedListener(event,data)
        self:updateUI()
    end
    self.speedUpListener=speedListener
    eventDispatcher:addEventListener("techslot.speedup",self.speedUpListener)

    local bkgY=G_SH-192*0.5-80
    local bkgSp=G_addSp_noPlist(self.bgLayer, "boatImage/newUI2/newUI_tech_bkg.jpg", ccp(0,0), {anchorCcp=ccp(0,0), childNum=1})
    bkgSp:setScaleY((G_SH-192-80)/875)
    self.topBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5,bkgY), "newUI_tech_bkg_blue.png", {anchorCcp=ccp(0.5,0.5), childNum=1})

    G_addLb(self.topBkg, ccp(90, 20), getlocal("newUI_speed_lb18"), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=3})
    G_addLb(self.topBkg, ccp(G_getW(self.topBkg)-90, 20), getlocal("newUI_speed_lb19"), G_getLS(20,18), {anchorCcp=ccp(1,0.5), childNum=3})

    local function clkLeftFun()
        print("left.....")
        if self.isLeft==true then
            do return end
        end
        self.isLeft=true
        self:updateUI()
    end
    G_addScale9Sp(self.bgLayer, ccp(0, bkgY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW*0.5, G_getH(self.topBkg)), {layerNum=self.layerNum, anchorCcp=ccp(0,0.5), childNum=2, touchNum=2, opacity=0, callFun=clkLeftFun})

    local function clkRightFun()
        print("right.....")
        if self.isLeft==false then
            do return end
        end
        self.isLeft=false
        self:updateUI()
    end
    G_addScale9Sp(self.bgLayer, ccp(G_SW, bkgY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW*0.5, G_getH(self.topBkg)), {layerNum=self.layerNum, anchorCcp=ccp(1,0.5), childNum=2, touchNum=2, opacity=0, callFun=clkRightFun})

    local function callFun()
        self:updateUI()
    end

    local function clkFun(a,b,tag)
        if self.isLeft==false and tag>4 then
            tag=tag-1
        end
        require "luascript/script/game/scene/gamedialog/portbuilding/techCenterLvDialog"
        local td=techCenterLvDialog:new()
        local techVo=technologyVoApi:getAllInfo2(self.isLeft)[tag]
        td:init(self.layerNum+1, techVo, callFun, self.gotoTab1)
    end

    local allTechData=technologyVoApi:getAllInfo2(self.isLeft)

    --------章节引导用逻辑start-----------
    local tempTechData=technologyVoApi:getAllInfo2(false)
    local guideLeft = nil
    local guideIdx = 1
    local guideLv = 0
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and taskCfg.type == "jq8" then
        for k, v in pairs(allTechData) do
            if v.isUnlock == 1 and v.status == 0 and v.level < taskCfg.num[2] then
                if v.level >= guideLv then
                    guideIdx = k
                    guideLv = v.level
                    guideLeft = true
                end
            end
        end
        for k, v in pairs(tempTechData) do
            if v.isUnlock == 1 and v.status == 0 and v.level < taskCfg.num[2] then
                if v.level >= guideLv then
                    guideIdx = k
                    guideLv = v.level
                    guideLeft = false
                end
            end
        end
        if guideLeft == nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("taskGuide_lb_noTech"),30)
            chapterTaskVoApi:stopCurStep()
        elseif guideLeft == true then
            self.isLeft=true
            chapterTaskVoApi:setGuideState(true,taskCfg,guideIdx+1)
            chapterTaskVoApi:startCurStep()
        elseif guideLeft == false then
            self.isLeft=false
            if guideIdx > 5 then
                guideIdx = guideIdx + 1
            end
            chapterTaskVoApi:setGuideState(true,taskCfg,guideIdx+1)
            chapterTaskVoApi:startCurStep()
        end
    end
    --------章节引导用逻辑end-----------
    
    local lx=50+148*0.5
    local sy=G_SH-360
    local sy2=G_is5x(sy-80, sy)
    local ih=G_is5x(200, 160)
    local iconPosTb={
        ccp(G_SW-lx, sy-ih*2), ccp(G_SW-lx, sy-ih), ccp(G_SW-lx, sy),
        ccp(G_SW*0.5, sy2-ih*2), ccp(G_SW*0.5, sy2-ih), ccp(G_SW*0.5, sy2),
        ccp(lx, sy-ih*2), ccp(lx, sy-ih), ccp(lx,sy)
    }
    self.iconTb={}
    for k,v in pairs(iconPosTb) do
        local techVo=allTechData[k] 
        local tcfg=techCfg[tonumber(techVo.id)]

        local posTb=iconPosTb[k]
        local iconBkg=G_addSp(self.bgLayer, posTb, self.isLeft and "tech_bkg_blue.png" or "tech_bkg_red.png", {anchorCcp=ccp(0.5,0.5), childNum=1, tag=k, layerNum=self.layerNum, touchNum=2, callFun=clkFun}) 
        
        local icon=G_addSp(self.bgLayer, posTb, tcfg.icon, {anchorCcp=ccp(0.5,0.5), childNum=1, tag=k, layerNum=self.layerNum, touchNum=2, callFun=clkFun}) 
        local lockSp
        if techVo.unlockIndex>buildingVoApi:getBuildingVoByBtype(8)[1].level then
            lockSp=G_addSp(self.bgLayer, posTb, "tech_blackBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=2}) 
            G_addSp(lockSp, ccp(G_getW(lockSp)*0.5, G_getH(lockSp)*0.5), "newUI_lock.png", {anchorCcp=ccp(0.5,0.5), childNum=2}) 
        end
        

        local iy=posTb.y-G_getH(icon)*0.5
        local lvBkg=G_addSp(self.bgLayer, ccp(posTb.x, iy), "newUI_tech_levelBkg_blue.png", {anchorCcp=ccp(0.5,0.5), childNum=2}) 
        local lvLb=G_addLb(self.bgLayer, ccp(posTb.x, iy+2), techVo.level, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=3})

        local wlb=G_addWrapLb(self.bgLayer, ccp(posTb.x-G_getW(icon)*0.5-5, iy-13), getlocal(tcfg.name), G_getLS(20,16), 160, {anchorCcp=ccp(0,1), childNum=2, lbType="center"})

        local eff=nil
        -- if techVo.status==1 then
        --     G_addOneEff(icon, ccp(G_getW(icon)*0.5, G_getH(icon)*0.5), 15, "newUI_tech_eff_"..(self.isLeft and "b" or "a"), {delay = 0.08})
        -- end

        self.iconTb[k]={icon, lvBkg, lvLb, wlb, lockSp, iconBkg, eff}
    end
    
    self:initPage()
    
end

function techCenterTab2:initPage()
    require "luascript/script/componet/pageDialog"
    require "luascript/script/game/scene/gamedialog/portbuilding/techCenterPage"
    local function callFun()
        self:updateUI()
    end
    self.pageTb={}
    local lList={}
    for i=1,2 do
        local pagePanel=techCenterPage:new(self)
        local layer=pagePanel:init(self.layerNum,i, i==1 and callFun)
        self.bgLayer:addChild(layer,1)
        layer:setPosition(ccp(0,0))
        lList[i]=layer
        self.pageTb[i]=pagePanel
    end

    local upLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=true
    local function onPage(topage)
        
    end
    local function moveFun(idx)
        -- idx 1 向左  2向右
        if idx==1 and self.upLayer.page==2 then
            return true
        elseif idx==2 and self.upLayer.page==1 then
            return true
        end
        return false
    end
    local posY = 90
    local leftBtnPos=ccp(20,posY)
    local rightBtnPos=ccp(G_SW-20,posY)
    upLayer:create("panelItemBg.png",CCSizeMake(G_SW-40,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(20,20),self.layerNum,1,lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,moveFun,nil,nil,"newUI_arrow_left.png")
    self.upLayer=upLayer
end

function techCenterTab2:tick()
    if self.pageTb then
        for k,v in pairs(self.pageTb) do
            v:tick()
        end
        local techVo,techVoTb=technologyVoApi:getCurLvTech()
        self.upLayer:setEnabled(#techVoTb>0)

        if #techVoTb<1 then
            if self.upLayer.page~=1 then
                self.upLayer:leftPage(nil, 1)
            end
        end
    end
end

function techCenterTab2:updateUI()
    print("techCenterTab2:updateUI()")
    local allTechData=technologyVoApi:getAllInfo2(self.isLeft)
    self.topBkg:initWithSpriteFrameName(self.isLeft and "newUI_tech_bkg_blue.png" or "newUI_tech_bkg_red.png")
    for k,v in pairs(self.iconTb) do
        local techVo=allTechData[k]
        if self.isLeft==false and k>4 then
            techVo=allTechData[k-1]
        end
        if self.isLeft==false and k==4 then
            v[1]:setPositionX(99999)
            v[2]:setPositionX(99999)
            v[3]:setString("")
            v[4]:setString("")
            if v[5] then
                v[5]:setPositionX(99999)
            end
            v[6]:setPositionX(99999)
        elseif techVo then
            local tcfg=techCfg[tonumber(techVo.id)]
            v[1]:initWithSpriteFrameName(tcfg.icon)
            v[2]:initWithSpriteFrameName(self.isLeft and "newUI_tech_levelBkg_blue.png" or "newUI_tech_levelBkg_red.png")
            v[3]:setString(techVo.level)
            v[4]:setString(getlocal(tcfg.name))

            v[6]:initWithSpriteFrameName(self.isLeft and "tech_bkg_blue.png" or "tech_bkg_red.png")

            if k==4 then
                if v[5] then
                    v[5]:setPositionX(G_SW*0.5)
                end
                v[1]:setPositionX(G_SW*0.5)
                v[2]:setPositionX(G_SW*0.5)
                v[6]:setPositionX(G_SW*0.5)
            end

            if techVo.status==1 and v[7]==nil then
                self.iconTb[k][7]=G_addOneEff(v[1], ccp(G_getW(v[1])*0.5, G_getH(v[1])*0.5), 15, "newUI_tech_eff_"..(self.isLeft and "b" or "a"), {delay = 0.08})
            elseif techVo.status~=1 and v[7] then
                v[7]:stopAllActions()
                v[7]:removeFromParentAndCleanup(true)
                v[7]=nil
            end


            v[3]:setColor(G_ColorWhite)
            local isMax=techVo.level>=playerVoApi:getMaxLvByKey("techMaxLevel") or techVo.level>=tonumber(techCfg[techVo.id].maxLevel)
            if isMax==true then
                v[3]:setString(getlocal("tech_level_max"))
            else
                local noRes=technologyVoApi:checkUpgradeRequire(techVo.id)
                if noRes==false then
                    v[3]:setColor(G_ColorRed)
                else
                    v[3]:setColor(G_ColorEquipGreen)
                end
            end

            if v[5] then
                if techVo.unlockIndex<=buildingVoApi:getBuildingVoByBtype(8)[1].level then
                    v[5]:setAnchorPoint(ccp(20,0.5))
                else
                    v[3]:setColor(G_ColorWhite)
                    v[5]:setAnchorPoint(ccp(0.5,0.5))
                end
            end
        end
    end
    for k,v in pairs(self.pageTb) do
        v:tick()
    end
end

function techCenterTab2:dispose()
    G_rp("boatImage/newUI2/newUI_techEff")
    for k,v in pairs(self.pageTb) do
        v:dispose()
    end
    self.upLayer:dispose()
    eventDispatcher:removeEventListener("techslot.speedup",self.speedUpListener)
end



