baseBuilding={}

function baseBuilding:new(bid)
    
    local nc={
      rgbv,
      needChange=false,
      ccprogress,
      lvTip,
      lvLb,
      parent,
      isArea=true,
      produceTipSp,
      curProduceTipTid,
      curProduceTipSp,
      buildAnimSp,
      specialIcon,
      fade=false,

      grayBuildOrder = 2005, -- 建筑灰色时的层级
      animOrder = 4000, -- 需要在黑色夜景层级只上的建筑动画层级，目前只有码头动画需要
      progressOrder = 4002, -- 建筑进度条的层级
      nameLbOrder = 4003, -- 建筑名称、等级、可建造图标、特殊标记图标的层级

      tvHeader = nil, -- 远洋中心头顶文字走马灯需要的tableview

      cueSp, --建筑功能提示sprite
      cueId, --当前建筑提示的id
      cuePosX=0,
      cuePosY=0,
      mainBuildSpPic=nil,

      moveSp = nil,--矿点移动选中框

      lastStatus = nil, -- 上一次建筑状态
    }
    setmetatable(nc,self)
    self.__index=self
    nc.bid=bid
    return nc
end

function baseBuilding:getBid()
    return self.bid
end

function baseBuilding:getBuildVo()
    return buildingVoApi:getBuildiingVoByBId(self.bid)
end

function baseBuilding:getName()
    return self:getBuildVo().name
end

function baseBuilding:getLevel()
    local vo = self:getBuildVo()
    if vo then
        return vo:getLevel()
    end
    return 0
end

function baseBuilding:getType()
    local vo = self:getBuildVo()
    if vo then
        return vo:getType()
    end
    return -1
end

function baseBuilding:getBuildType()
    local vo = self:getBuildVo()
    if vo then
        return vo:getBuildType()
    end
    return 0
end

function baseBuilding:getStatus()
    local vo = self:getBuildVo()
    if vo then
        return vo:getStatus()
    end
    return -2
end

function baseBuilding:initLastStatus()
    if self.lastStatus == nil then
        self.lastStatus = self:getStatus()
    end
end

function baseBuilding:setLastStatus(value)
    self.lastStatus = value
end

function baseBuilding:getLastStatus()
    return self.lastStatus
end

function baseBuilding:getPercent()
    return self:getBuildVo().upgradePercent
end

function baseBuilding:getNeedChange() --需要换图片时设置true
    return self.needChange
end

function baseBuilding:getNameAndLevel(level)
    local buildName = nil
    -- getType()可能越界
    if buildingCfg[self:getType()]==nil then
        buildName = ""
    else
        buildName = getlocal(buildingCfg[self:getType()].buildName)
    end
    if self:getType() == 21 then
        return buildName
    end
    if level~=nil then 
        if level=="" then
            return buildName
        else
            return (buildName.." Lv."..level)
        end 
    else
        return (buildName.." Lv."..self:getLevel())
    end 
end

function baseBuilding:show(pscene,changeImage,ttg)
    -- print("baseBuilding:show @",changeImage,self:getBid(), self:getType(),self:getStatus())

    self.initFlag = false

    self:initLastStatus()

    self.parent=pscene
    self.needChange=false

    local function clickBuilding()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:clickBuilding()
    end

    local _posX, _posY = self:getHomeCfgPos()

    self:changeImageHandler(changeImage)

    -- 排除未建造的资源内矿
    if self:getType() ~= -1 then
        self.isArea=false
        local function unOpenBuildingFunc()
            if G_getBHVersion()==2 then
                do return end
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage180"),30)
        end

        
		local buildSpPic = buildingCfg[self:getType()].style
        if self:getType() == 7 then
            local pic = baseSkinVoApi:getUseBuildingPic()
            if pic then
                buildSpPic = pic
            elseif base.worldCupSwitch == 1 then
                if base.worldCupVersion == 3 then
                    buildSpPic = "mainBuildCup.png"
                elseif base.worldCupVersion == 4 then
                    buildSpPic = "mainBuildCup_v5.png"
                end                        
            end
            self.mainBuildSpPic = buildSpPic
        elseif self:getType() == 117 or self:getType() == 118 then
            self.mainBuildSpPic = buildSpPic
        end

        self.buildSp=LuaCCSprite:createWithSpriteFrameName(buildSpPic,clickBuilding)
        
        -- 非资源内矿型建筑
        if self:getBid()<16 or self:getBid()>100 then
            if self:getStatus()==0 then -- 可建造 围栏+塔吊
                self:showBuildRuins()
                self:showCanBuildAction()
                self.buildSp:setVisible(false)
            elseif self:getStatus() <= -1 then -- 未解锁 废墟
                self:showBuildRuins()
                if self:getBuildVo():getBuildType() ~= 1 then
                    self.buildSp:setVisible(false)
                end

                local tCfg=hcgcVoApi:isTaskIngByType_makeTank(self:getBid())
                if tCfg and tCfg.index==hcgcVoApi:getCurTask1Idx() then
                    local _posX,_posY=homeCfg:getBuildingPosById(self:getBid())
                    self.hcTipsSp=G_addSp(self.parent.sceneSp, ccp(_posX, _posY+100), "hcgc_clean_icon.png", {anchorCcp=ccp(0.5,0), layerNum=0, touchNum=2, callFun=clickBuilding})
                end
            else
                self.buildSp:setVisible(true)

                if hcgcVoApi:isShowMakeTips(self:getBid())==true then
                    local _posX,_posY=homeCfg:getBuildingPosById(self:getBid())
                    self.hcTipsSp=G_addSp(self.parent.sceneSp, ccp(_posX, _posY+100), "hcgc_clean_icon.png", {anchorCcp=ccp(0.5,0), layerNum=0, touchNum=2, callFun=clickBuilding})
                end
            end
        end

        self:showBuildAnim()

        self.rgbv=255
        -- 建筑名称及等级
        local function lvTipFunc( ... )
        end
        self.lvTip=CCSprite:createWithSpriteFrameName("building_name_bg.png")
        
        self.lvLb=GetTTFLabel(self:getNameAndLevel(),24)
        self.lvTip:setVisible(false)
        self.lvLb:setVisible(false)
        self.lvLb:setColor(G_Color_Build_Name)

        if self:getLevel()<=0 then
            self.lvLb:setString(self:getNameAndLevel(""))
        end
        -- 指挥中心头顶led
        if(self:getType()==7)then
            self.specialIcon=CCSprite:createWithSpriteFrameName("ProductTankDialog.png")
            self.specialIcon:setAnchorPoint(ccp(0.5,0))
            self.specialIcon:setTag(1)
        end
        -- 作战中心的头顶图标
        if(self:getType()==16)then
            self.specialIcon=CCSprite:createWithSpriteFrameName("ProductTankDialog.png")
            self.specialIcon:setAnchorPoint(ccp(0.5,0))
        end
        -- 远洋中心
        if base.oceanCenterSwitch~=0 and self:getType()==102 then
            self.specialIcon=CCSprite:createWithSpriteFrameName("ProductTankDialog.png")
            self.specialIcon:setAnchorPoint(ccp(0.5,0))
            self.specialIcon:setTag(1)
        end

        if(self.specialIcon)then
            self.specialIcon:setVisible(false)
        end

        self.lvTip:setAnchorPoint(CCPointMake(0.5,0.5))
        local tagPointSub=buildingCfg[self:getType()].tagPos
        if self:getType()==15 and self:getLevel()==0 and allianceVoApi:getSelfAlliance() then
            self.lvLb:setString(self:getNameAndLevel(1))
        end

        --以下设置等级和可建造图标的坐标 设置建筑头顶图标的坐标
        local tipX,tipY,headX,headY = self:getTopHeadPos()

        local lvTipScaleY = (self.lvLb:getContentSize().height+15) / self.lvTip:getContentSize().height
        self.lvTip:setScaleY(lvTipScaleY)
        --以上设置等级图标
        self.lvTip:setPosition(ccp(_posX+tagPointSub.x+tipX,_posY+tagPointSub.y+tipY))
        self.lvLb:setPosition(ccp(_posX+tagPointSub.x+tipX,_posY+tagPointSub.y+tipY))
        self.cuePosX = _posX+tagPointSub.x+headX
        self.cuePosY = _posY+tagPointSub.y+headY
        if pscene.nameBgBatchNode~=nil then
            pscene.nameBgBatchNode:addChild(self.lvTip)
        else
            pscene.sceneSp:addChild(self.lvTip,self.nameLbOrder)
        end
        pscene.sceneSp:addChild(self.lvLb,self.nameLbOrder)

        local xDiff = headX
        local yDiff = headY
        if(self.specialIcon)then
            self.specialIcon:setPosition(ccp(_posX+tagPointSub.x+xDiff,_posY+tagPointSub.y+yDiff))
            pscene.sceneSp:addChild(self.specialIcon,self.nameLbOrder)
        end
        
    elseif self:getBid()>=16 then --home显示地块
        self.isArea=true
        -- _posX = _posX - 10
        -- _posY = _posY - 17
        if homeCfg.buildingUnlock[self:getBid()].type == 4 then
            self.buildSp=LuaCCSprite:createWithSpriteFrameName("di_kuai_tai.png",clickBuilding)
        else
            self.buildSp=LuaCCSprite:createWithSpriteFrameName("di_kuai_normal.png",clickBuilding)
        end
        self.rgbv=255
    end

    local touchPriority = 0
    local buildZorder = 500 -- 初始层级
    -- 科研中心占用面积太大，所以触摸优先级降低，防止挡住旁边的建筑触摸
    if self:getBid()==3 then
        touchPriority = 3
    elseif self:getBid()==122 then -- 机甲优先级降低，防止影响将领学院的触摸
        touchPriority = 1
    elseif self:getBid()==102 then
        touchPriority = 2
    elseif self:getBid()==103 or self:getBid()==107 or self:getBid()==110 then
        touchPriority = 1
    elseif self:getBid() == 116 or self:getBid() == 112 then -- 战争指挥部有点不好点，降低旁边建筑的触摸优先级
        touchPriority = 2
    elseif self:getBid() == 118 then
        buildZorder = 498
    elseif self:getBid() == 120 then
        touchPriority = 3
    elseif self:getBid() == 121 then
        buildZorder = 490
    elseif self:getBid() == 123 then
        buildZorder = 499
    elseif self:getBid() == 124 then    --战略中心
        touchPriority = -1
        buildZorder = 498
    elseif self:getBid() == 125 then    --舰队编制
        buildZorder = 499
    elseif self:getBid() == 126 then    --海神雕像
        buildZorder = 499
        touchPriority = -1
    elseif self:getBid() == 127 then    --深海秘宝
        buildZorder = 499
        touchPriority = -1
    elseif self:getBid() == 128 then
        buildZorder = 499
        touchPriority = -1
    elseif self:getBid() == 129 then
        buildZorder = 499
        touchPriority = -1
    end
    self.buildSp:setTouchPriority(touchPriority)
    self.buildSp:setIsSallow(true)
    self.buildSp:setAnchorPoint(ccp(0.5,0.5))    
    self.buildSp:setPosition(ccp(_posX,_posY))
    local bxx,byy=homeCfg:getBuildingPosById(self:getBid())
    
    if pscene.buildBatchNode2~=nil and (self.mainBuildSpPic == "mainBuild_forSkin_11.png"  or self.mainBuildSpPic == "mainBuild_forSkin_12.png" 
        or self.mainBuildSpPic == "mainBuild_forSkin_13.png" or self.mainBuildSpPic == "mainBuild_forSkin_14.png" 
        or self.mainBuildSpPic == "junzhen_build.png" or self.mainBuildSpPic == "infostation_build.png" or self.mainBuildSpPic == "mainBuild_forSkin_32.png" or self.mainBuildSpPic == "mainBuild_forSkin_34.png"
        or self.mainBuildSpPic == "mainBuild_forSkin_15.png" or self.mainBuildSpPic == "mainBuild_forSkin_16.png" or self.mainBuildSpPic == "mainBuild_forSkin_29.png"
        or self.mainBuildSpPic == "mainBuild_forSkin_17.png" or self.mainBuildSpPic == "mainBuild_forSkin_18.png" or self.mainBuildSpPic == "mainBuild_forSkin_30.png" or self.mainBuildSpPic == "mainBuild_forSkin_52.png"
        or self.mainBuildSpPic == "mainBuild_forSkin_19.png" or self.mainBuildSpPic == "mainBuild_forSkin_20.png" or self.mainBuildSpPic == "mainBuild_forSkin_21.png" or self.mainBuildSpPic == "mainBuild_forSkin_22.png" or self.mainBuildSpPic == "mainBuild_forSkin_23.png" or self.mainBuildSpPic == "mainBuild_forSkin_25.png" or self.mainBuildSpPic == "mainBuild_forSkin_26.png" or self.mainBuildSpPic == "mainBuild_forSkin_27.png" or self.mainBuildSpPic == "mainBuild_forSkin_28.png" or self.mainBuildSpPic == "mainBuild_forSkin_31.png" or self.mainBuildSpPic == "mainBuild_forSkin_33.png" or self:getBid() == 120 or self:getType() == 121 or self:getType() == 122 or self:getType() == 123 or self:getType() == 124 or self:getType() == 126 or self:getType() == 21) then

        pscene.buildBatchNode2:addChild(self.buildSp,buildZorder)
        if self.mainBuildSpPic == "mainBuild_forSkin_16.png" then
            self.buildSp:setPosition(self.buildSp:getPositionX()- 50 , self.buildSp:getPositionY() +  100)
        end
    elseif pscene.buildBatchNode3~=nil and self.mainBuildSpPic == "mainBuild_forSkin_35.png" or self.mainBuildSpPic == "mainBuild_forSkin_36.png" or self.mainBuildSpPic == "mainBuild_forSkin_37.png" or self.mainBuildSpPic == "mainBuild_forSkin_38.png" or self.mainBuildSpPic == "mainBuild_forSkin_39.png"
        or self.mainBuildSpPic == "mainBuild_forSkin_40.png" or self.mainBuildSpPic == "mainBuild_forSkin_41.png" or self.mainBuildSpPic == "mainBuild_forSkin_42.png" or self.mainBuildSpPic == "mainBuild_forSkin_43.png" or self:getType() == 125 
        or self.mainBuildSpPic == "mainBuild_forSkin_44.png" or self.mainBuildSpPic == "mainBuild_forSkin_45.png"  or self.mainBuildSpPic == "mainBuild_forSkin_46.png"  or self.mainBuildSpPic == "mainBuild_forSkin_47.png" or self.mainBuildSpPic == "mainBuild_forSkin_48.png" or self.mainBuildSpPic == "mainBuild_forSkin_49.png" or self.mainBuildSpPic == "mainBuild_forSkin_50.png" or self.mainBuildSpPic == "mainBuild_forSkin_51.png" or self.mainBuildSpPic == "mainBuild_forSkin_53.png" or self.mainBuildSpPic == "mainBuild_forSkin_54.png" or self.mainBuildSpPic == "mainBuild_forSkin_55.png" or self.mainBuildSpPic == "mainBuild_forSkin_56.png" or self.mainBuildSpPic == "mainBuild_forSkin_57.png" or self.mainBuildSpPic == "mainBuild_forSkin_58.png" or self.mainBuildSpPic == "mainBuild_forSkin_59.png" or self.mainBuildSpPic == "mainBuild_forSkin_60.png" or self.mainBuildSpPic == "mainBuild_forSkin_61.png" or self.mainBuildSpPic == "mainBuild_forSkin_62.png" or self.mainBuildSpPic == "mainBuild_forSkin_63.png" or self.mainBuildSpPic == "mainBuild_forSkin_64.png" or self.mainBuildSpPic == "mainBuild_forSkin_65.png" or self.mainBuildSpPic == "mainBuild_forSkin_66.png"or self.mainBuildSpPic == "mainBuild_forSkin_67.png" or self.mainBuildSpPic == "mainBuild_forSkin_68.png" or self.mainBuildSpPic == "mainBuild_forSkin_69.png" or self.mainBuildSpPic == "mainBuild_forSkin_70.png" or self.mainBuildSpPic == "mainBuild_forSkin_71.png" or self.mainBuildSpPic == "mainBuild_forSkin_72.png" or self.mainBuildSpPic == "mainBuild_forSkin_73.png" or self.mainBuildSpPic == "mainBuild_forSkin_74.png" or self:getType() == 128 or self:getType() == 129 then

        pscene.buildBatchNode3:addChild(self.buildSp,buildZorder)
    elseif pscene.buildBatchNode~=nil then
        pscene.buildBatchNode:addChild(self.buildSp)
    end

    -- 123建筑下面加了个新地块
    -- if self:getType() == 123 then
    --     G_addSp(pscene.buildBatchNode2, ccp(_posX-10,_posY-33), "di_kuai_build.png", {anchorCcp=ccp(0.5,0.5), childNum=buildZorder-1, noTouch=true})
    -- end

    if self:getType() == 7 then -- 基地皮肤需要调一下图片比例
        local scaleValue = baseSkinVoApi:getSkinShowScale()
        self.buildSp:setScale(scaleValue)
    end

    if self:getBid()==106 then
        self.buildSp:setScale(0.9)
    end

    if self:getBid()==108 then
        self.buildSp:setScale(0.95)
    end

    if self:getBid()==112 then
        self.buildSp:setScale(0.9)
    end

    if self:getBid()==111 and self.buildSp then
        self.buildSp:setScale(0.88)
    end

    if self:getBid()==115 and self.buildSp then
        self.buildSp:setScale(0.9)
    end

    if self:getBid()==117 and self.buildSp then
        self.buildSp:setScale(0.9)
    end

    if self:getBid()==122 then -- 刷新机甲建筑展示的机器人
        self:refreshMechaShow()
    end

    if self:getBid()==126 then 
        self.buildSp:setScale(0.8)
        self:refreshPoseidonShow(true)
    end

    if self:getBid()==127 then 
        -- self.buildSp:setScale(0.8)
        -- self:refreshPoseidonShow(true)
    end

    self.initFlag = true
end

function baseBuilding:tick()

    if self.initFlag ~= true then
        do return end
    end

    if self.isArea==true and self:getType()~=-1 then  --有了建筑了但没有显示图片
        self:show(self.parent,true)
        -- print("tick return false @1", self:getBid())
        do return false end
    end

    if self.buildSp == nil then
        do return end
    end

    local bRet = self:refreshLevelUpProgressBar()
    if bRet == false then
        print("level up return false @5")
        do return false end
    end
    self:refreshNameAndLevelLabel()

    if (self:getBid()==11 or self:getBid()==12) and self:getStatus() <= -1 then
        if self.hcTipsSp==nil then
            local tCfg=hcgcVoApi:isTaskIngByType_makeTank(self:getBid())
            if tCfg and tCfg.index==hcgcVoApi:getCurTask1Idx() then
                local _posX,_posY=homeCfg:getBuildingPosById(self:getBid())
                self.hcTipsSp=G_addSp(self.parent.sceneSp, ccp(_posX, _posY+100), "hcgc_clean_icon.png", {anchorCcp=ccp(0.5,0), layerNum=0, touchNum=2, callFun=clickBuilding})
            end
        end
    elseif hcgcVoApi:isShowMakeTips(self:getBid())==true then
        if self.hcTipsSp==nil then
            local _posX,_posY=homeCfg:getBuildingPosById(self:getBid())
            self.hcTipsSp=G_addSp(self.parent.sceneSp, ccp(_posX, _posY+100), "hcgc_clean_icon.png", {anchorCcp=ccp(0.5,0), layerNum=0, touchNum=2, callFun=clickBuilding})
        end
    elseif (self:getBid()==11 or self:getBid()==12) and self.hcTipsSp~=nil and self:getStatus()~=-1 then
        self.hcTipsSp:removeFromParentAndCleanup(true)
        self.hcTipsSp=nil
    end

    if self:getStatus() >= 1 then
        if self.buildAnimSp and self.buildAnimSp:isVisible() == false then
            self.buildAnimSp:setVisible(true)
        end
        local flag = portScene:initNightLight(self:getBid(), self:getType())
        if flag == true then
            -- print("tick return false @2", self:getBid())
            do return false end
        end
    end

    if self:getBuildType() ~= 1 then
        -- 判断是否需要显示建造动画
        if self:getLastStatus() <= -1 and self:getStatus() == 0 then
            self:showCanBuildAction()
        elseif self:getLastStatus() <= 0 and self:getStatus() >= 1 then
            -- 解锁之后移除掉废墟效果
            self:removeBuildRuins()
             -- print("tick return false @3", self:getBid())
            do return false end
        end
    end
    
    self:refreshBuildTopIcon()

    if self.buildSp and self.parent and self.parent.sceneSp and self:getStatus() >= 1 then
        --建筑功能提示处理
        if self.cueSp==nil then
            local flag,tipData=buildingCueMgr:getBuildCueStep(self:getType())
            if flag and flag==true then
                self:showBuildCue(tipData)
            end
        else
            if self.cueId then
                local flag,tipData=buildingCueMgr:getBuildCueStep(self:getType(),self.cueId)
                if flag==nil or flag==false then --提示结束
                    self:removeBuildCue()
                elseif flag==true and tipData and tipData.id then 
                    if self.cueId > tipData.id then--有优先级高的提示出来
                        self:removeBuildCue()
                        self:showBuildCue(tipData)
                    elseif self.cueId == tipData.id and self.cuePic ~= tipData.pic then--图标发生变化（战术组件时修改）
                        self:removeBuildCue()
                        self:showBuildCue(tipData)
                    end
                end
            end
        end
    end

    if self:getType() == 7 then
        local buildSpPic = buildingCfg[self:getType()].style
        local pic = baseSkinVoApi:getUseBuildingPic()
        if pic then
            buildSpPic = pic
            if (buildSpPic == "mainBuild_forSkin_4.png") or (buildSpPic == "mainBuild_forSkin_8.png") or (buildSpPic == "mainBuild_forSkin_9.png") or (buildSpPic == "mainBuild_forSkin_32.png")
                or (buildSpPic == "mainBuild_forSkin_10.png") or (buildSpPic == "mainBuild_forSkin_13.png") or (buildSpPic == "mainBuild_forSkin_14.png") 
                or (buildSpPic == "mainBuild_forSkin_15.png") or (buildSpPic == "mainBuild_forSkin_16.png") or (buildSpPic == "mainBuild_forSkin_17.png") 
                or (buildSpPic == "mainBuild_forSkin_18.png") or (buildSpPic == "mainBuild_forSkin_19.png") or (buildSpPic == "mainBuild_forSkin_20.png")
                or (buildSpPic == "mainBuild_forSkin_21.png") or (buildSpPic == "mainBuild_forSkin_22.png") or (buildSpPic == "mainBuild_forSkin_23.png")
                or (buildSpPic == "mainBuild_forSkin_24.png") or (buildSpPic == "mainBuild_forSkin_25.png") or (buildSpPic == "mainBuild_forSkin_27.png") or (buildSpPic == "mainBuild_forSkin_48.png") or buildSpPic == "mainBuild_forSkin_71.png" or buildSpPic == "mainBuild_forSkin_72.png" or buildSpPic == "mainBuild_forSkin_73.png"  then
                self.buildSp:setOpacity(0)
            else
                self.buildSp:setOpacity(255)
            end
        elseif base.worldCupSwitch == 1 then
            if base.worldCupVersion == 3 then
                buildSpPic = "mainBuildCup.png"
            elseif base.worldCupVersion == 4 then
                buildSpPic = "mainBuildCup_v5.png"
            end
        end
        if self.mainBuildSpPic ~= buildSpPic then
            self:show(self.parent,true)
            portScene:removeNightLight(self:getBid()) -- 移除灯光
            portScene:initNightLight(self:getBid(), self:getType())
            -- print("tick return false @4", self:getBid())
            do return false end
        end
    end
end

function baseBuilding:showBuildCue(tipData)
    if tipData then
        self:removeBuildCue()
        self.cueId=tipData.id
        self.cuePic = tipData.pic
        -- print("self:getType(),self.cueId===",self:getType(),self.cueId,tipData.isClick,tipData.pic)
        if tipData and tipData.isClick and tipData.pic then
            local function cueHandler()
                local function callback()
                    self:removeBuildCue()
                end
                buildingCueMgr:cueHandler(self:getType(),tipData.id,callback)
            end
            -- print("showBuildCue",tipData.pic,self:getBid(),self.cuePosX,self.cuePosY)
            if tipData.isClick==0 then
                self.cueSp=LuaCCSprite:createWithSpriteFrameName("ProductTankDialog.png",cueHandler)
            else
                self.cueSp=LuaCCSprite:createWithSpriteFrameName("head_icon_orange_bg.png",cueHandler)
            end
            if self.cueSp then
                local iconSize = 70
                local start = string.find(tipData.pic,"tactical") 
                if start ~= nil then
                    local picTb = Split(tipData.pic,"_")
                    local showId = picTb[3]
                    local icon
                    if picTb[2] == "chip" then
                        local chipId,chipStatus = tacticalVoApi:getChipStatusById(showId)
                        icon=tacticalVoApi:getChipIconById(showId,chipStatus)
                    else
                        icon=tacticalVoApi:getTacticalIconByPos(showId)
                    end
                    if icon then
                        icon:setScale(40/icon:getContentSize().width)
                        icon:setPosition(ccp(self.cueSp:getContentSize().width/2,self.cueSp:getContentSize().height/2+6))
                        self.cueSp:addChild(icon)
                    end
                else
                    if tipData.pic == "warstatue_s9.png" then
                        -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                        -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warStatue/warStatueImages.plist")
                        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                        iconSize = 60
                    -- elseif tipData.pic == "alliance_tip7.png" then
                    --     iconSize = 50
                    end
                    local icon=CCSprite:createWithSpriteFrameName(tipData.pic)
                    icon:setScale(iconSize/icon:getContentSize().width)
                    icon:setPosition(ccp(self.cueSp:getContentSize().width/2,self.cueSp:getContentSize().height/2+6))
                    self.cueSp:addChild(icon)
                end

                self.cueSp:setAnchorPoint(ccp(0.5,0))
                self.cueSp:setTouchPriority(-11)
                self.cueSp:setPosition(ccp(self.cuePosX,self.cuePosY))
                self.parent.sceneSp:addChild(self.cueSp,self.nameLbOrder)
                if tipData.isClick==1 then
                    local num=self.cueSp:numberOfRunningActions() or 0
                    if num==0 then
                        self.cueSp:runAction(self:getBuildAnimy())
                    end
                end
            end
        end
    end
end

function baseBuilding:removeBuildCue()
    if self.cueSp then
        self.cueSp:removeFromParentAndCleanup(true)
        self.cueSp=nil
    end
    self.cueId=nil
    self.cuePic = nil
end

--设置特殊图标的显示与否
--param type: 要显示哪个特殊图标, 1是个人跨服战, 2是工会跨服战, 3是世界争霸, 4是指挥中心led
--param visible: 显示与否
--param bType: 建筑的type
--param showFlag: 远洋中心LED显示的状态  白天和夜晚图片不一样
function baseBuilding:setSpecialIconVisible(type,isVisible,bType,showFlag)

    if bType==7 then
        self:showServerNews(type,isVisible,showFlag)
    elseif bType==12 then
        if(self.specialIcon)then
            self.specialIcon:setVisible(isVisible)
            if playerVoApi:getPlayerLevel()<20 then
              self.specialIcon:setVisible(false)
            end
        end
    elseif bType==101 then
        if(self.specialIcon)then
            self.specialIcon:setVisible(isVisible)
            local child1
            local child2
            child1=tolua.cast(self.specialIcon:getChildByTag(1),"CCSprite")
            child2=tolua.cast(self.specialIcon:getChildByTag(2),"CCSprite")

            if type==1 then
              if child1 then
                child1:setVisible(isVisible)
              end
              if child2 then
                child2:setVisible(flag)
              end
            else
              if child1 then
                child1:setVisible(flag)
              end
              if child2 then
                child2:setVisible(isVisible)
              end
            end
        end
    elseif bType==102 then -- 远洋中心
        self:showServerNews(type,isVisible,showFlag)
    else
        if(self.specialIcon)then
            if(isVisible)then
                local child=tolua.cast(self.specialIcon:getChildByTag(type),"CCSprite")
                if(child)then
                    child:setVisible(true)
                    self.specialIcon:setVisible(true)
                else
                    local tmpIcon
                    if(type==4)then
                        --tmpIcon=CCSprite:createWithSpriteFrameName("RegionalStationsIcon.png")
                        --if(tmpIcon==nil)then
                            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWar.plist")
                            tmpIcon=CCSprite:createWithSpriteFrameName("RegionalStationsIcon.png")
                        --end
                    elseif(type==7)then--异元战场
                        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/dimensionalWar/dimensionalWar.plist")
                        tmpIcon=CCSprite:createWithSpriteFrameName("dimensionalWarIcon.png")
                    end
                    if(tmpIcon)then
                        tmpIcon:setTag(type)
                        tmpIcon:setPosition(ccp(self.specialIcon:getContentSize().width/2-0.5,self.specialIcon:getContentSize().height/2+6))
                        tmpIcon:setScale(60/tmpIcon:getContentSize().width)
                        self.specialIcon:addChild(tmpIcon)
                        self.specialIcon:setVisible(true)
                    end
                end
            else
                self.specialIcon:setVisible(false)
            end
        end
    end
end


function baseBuilding:showNotice()
  if newGuidMgr:isNewGuiding() then --新手引导
    do
        return
    end
  end

  if self.buildSp and self.fade==false then
    self.fade=true
    local function funcEnd( ... )
      self.fade=false
    end
    local func = CCCallFunc:create(funcEnd)
    local fadeOut=CCTintTo:create(0.8,80,80,80)
    local fadeIn=CCTintTo:create(0.8,self.rgbv,self.rgbv,self.rgbv)
    local arr = CCArray:create()
    arr:addObject(fadeOut)
    arr:addObject(fadeIn)
    arr:addObject(func)
    local seq=CCSequence:create(arr)
    self.buildSp:runAction(seq)
  end
end

-- 在建筑上方的LED显示新闻    wType:大战类型  isVisible:是否显示  showFlag:当前显示的白天还是晚上
function baseBuilding:showServerNews(wType,isVisible,showFlag)
    if base.oceanCenterSwitch~=1 and wType~=4 then
        do return end
    end
    if wType==nil then
        do return end
    end
    if isVisible==nil then
        isVisible = false
    end
    -- 显示头顶图标为：flag=1  显示头顶LED：flag=2  否则隐藏
    local flag = 1
    if wType==1 then -- 个人跨服战
        local status = serverWarPersonalVoApi:checkStatus()
        if status>0 and status<30 then
            flag = 1
        elseif status==30 then
            flag = 2
        end
    elseif wType==2 then -- 军团跨服战
        flag = 1
        if SizeOfTable(serverWarTeamVoApi:getWinnerName())>0 then
            flag = 2
        end
    elseif wType==3 then -- 世界争霸
        flag = 1
        if SizeOfTable(worldWarVoApi:getWinnerName())>0 then
            flag = 2
        end
    elseif wType==4 then -- 指挥中心头顶led
        flag = 2
    elseif wType==6 then -- 群雄争霸
        flag = 1
        if SizeOfTable(serverWarLocalVoApi:getWinnerName())>0 then
            flag = 2
        end
    end
    -- 跨服战结束时，更换头顶图标，显示冠军LED
    if wType~=nil and flag==1 then
        if self.specialIcon then
            if isVisible==true then
                local child=tolua.cast(self.specialIcon:getChildByTag(3),"CCSprite")
                if(child)then
                    child:setVisible(true)
                    self.specialIcon:setVisible(true)
                else
                    local tmpIcon
                    if(wType==1)then
                        tmpIcon=CCSprite:createWithSpriteFrameName("serverWarPIcon.png")
                    elseif(wType==2)then
                        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("worldWar/worldWarCommon.plist")
                        tmpIcon=CCSprite:createWithSpriteFrameName("serverWarTIcon.png")
                    elseif(wType==3)then
                        tmpIcon=CCSprite:createWithSpriteFrameName("ww_icon.png")
                        if(tmpIcon==nil)then
                            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("worldWar/worldWarCommon.plist")
                            tmpIcon=CCSprite:createWithSpriteFrameName("ww_icon.png")
                        end
                    elseif(wType==5)then
                        -- tmpIcon=CCSprite:createWithSpriteFrameName("platWarIcon.png")
                        -- if(tmpIcon==nil)then
                        --     CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/platWar/platWarImage.plist")
                        --     tmpIcon=CCSprite:createWithSpriteFrameName("platWarIcon.png")
                        -- end
                    elseif(wType==6)then
                        tmpIcon=CCSprite:createWithSpriteFrameName("serverWarLocalIcon.png")
                        if(tmpIcon==nil)then
                            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverWarLocal/serverWarLocalIcon.plist")
                            tmpIcon=CCSprite:createWithSpriteFrameName("serverWarLocalIcon.png")
                        end
                    end
                    if(tmpIcon)then
                        tmpIcon:setTag(3)
                        tmpIcon:setPosition(ccp(self.specialIcon:getContentSize().width/2-0.5,self.specialIcon:getContentSize().height/2+6))
                        tmpIcon:setScale(55/tmpIcon:getContentSize().width)
                        self.specialIcon:addChild(tmpIcon)
                        self.specialIcon:setVisible(true)
                    end
                end
            else
                self.specialIcon:setVisible(false)
            end
        end
    elseif flag==2 then
        -- 更换背景
        if self.specialIcon and self.specialIcon:getTag()~=showFlag then
            -- 停止所有动作
            self.specialIcon:stopAllActions()
            -- 夜晚深度
            local nightDeep = portScene:checkNightLight()
            -- 获取led图片  白天或者晚上
            local function getPicName(idx)
                local firstName
                if self:getBid()==1 then
                    firstName = "main_base"
                elseif self:getBid()==102 then
                    firstName = "ocean_center"
                end
                local picName = firstName.."_led_day_"..idx..".png"
                -- 入夜的时候变换
                if nightDeep~=false then
                    picName = firstName.."_led_night_"..idx..".png"
                end
                return picName
            end
            -- 需要更换图片
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(getPicName(1))
            if frame then
                self.specialIcon:setDisplayFrame(frame)
            end
            local buildPosX,buildPosY=homeCfg:getBuildingPosById(self:getBid())
            if self:getBid()==1 then
                self.specialIcon:setAnchorPoint(ccp(0.5,0.5))
                buildPosX = buildPosX - 32
                buildPosY = buildPosY + 85.5
            elseif self:getBid()==102 then
                buildPosX = buildPosX-30
                buildPosY = buildPosY + 15
            end
            self.specialIcon:setPosition(ccp(buildPosX,buildPosY))
            self.specialIcon:setTag(showFlag)
            self.specialIcon:setVisible(true)

            if self:getBid()==102 then
                local pzArr=CCArray:create()
                for kk=1,2 do
                    local nameStr = getPicName(kk)
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr:addObject(frame)
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.6)
                local animate=CCAnimate:create(animation)
                local repeatForever = CCRepeatForever:create(animate)
                self.specialIcon:runAction(repeatForever)
            end

            -- 移除里面的图标
            local child=tolua.cast(self.specialIcon:getChildByTag(3),"CCSprite")
            if child then
                child:removeFromParentAndCleanup(true)
                child = nil
            end

            local viewSize = CCSizeMake(self.specialIcon:getContentSize().width-17,self.specialIcon:getContentSize().height)
            
            -- tableview不为空，则reloadData()
            if self.tvHeader==nil then
                -- 利用tableview自带的遮罩效果，来实现文字走马灯
                local function callBack(handler,fn,idx,cel)
                    if fn=="numberOfCellsInTableView" then
                        return 1
                    elseif fn=="tableCellSizeForIndex" then
                        return CCSizeMake(self.specialIcon:getContentSize().width-17,self.specialIcon:getContentSize().height)   
                    elseif fn=="tableCellAtIndex" then
                        local cell=CCTableViewCell:new()
                        cell:autorelease()
                        -- 只需要一行
                        if idx==0 then
                            local winnerVo = nil
                            if wType==1 then
                                winnerVo = serverWarPersonalVoApi:getWinnerName()
                            elseif wType==2 then
                                winnerVo = serverWarTeamVoApi:getWinnerName()
                            elseif wType==3 then
                                winnerVo = worldWarVoApi:getWinnerName()  
                            elseif wType==6 then
                                winnerVo = serverWarLocalVoApi:getWinnerName()
                            end
                            local playerName = ""
                            local playerServer = ""
                            if winnerVo~=nil then
                                playerName = winnerVo.name or ""
                                playerServer = winnerVo.serverName or ""
                            end
                            -- 新闻字符串
                            local newsStr = ""
                            if wType==1 then
                                -- 跨服战led文字
                                newsStr = getlocal("server_war_personal_winner_led",{playerServer,playerName})
                            elseif wType==2 then
                                -- 军团跨服战led文字
                                newsStr = getlocal("serverwarteam_winner_led",{playerServer,playerName})
                            elseif wType==3 then
                                -- 世界争霸赛led文字
                                newsStr = getlocal("world_war_winner_led",{playerServer,playerName})
                            elseif wType==4 then
                                -- 指挥中心头顶led文字
                                newsStr = G_mainBaseShowLED
                            elseif wType==6 then
                                newsStr = getlocal("serverWarLocal_winner_led",{playerServer,playerName})
                            end
                            -- 新闻文字label
                            local newsLb = GetTTFLabel(newsStr,20)
                            newsLb:setAnchorPoint(ccp(0,0.5))
                            newsLb:setPosition(ccp(self.specialIcon:getContentSize().width,self.specialIcon:getContentSize().height-10))
                            newsLb:setColor(G_ColorYellowDay)
                            cell:addChild(newsLb)
                            -- 角度   x与y的转角不同，来产生立体效果
                            local angle = 5
                            newsLb:setRotationX(angle)
                            newsLb:setRotationY(-27)
                            -- 文字长度
                            local length = newsLb:getContentSize().width+self.specialIcon:getContentSize().width
                            -- x轴需要走过的长度
                            local cos20 = math.cos(math.rad(27))
                            local xLength = length*cos20
                            -- y轴需要走过的长度
                            local sin20 = math.sin(math.rad(27))
                            local yLength = length*sin20
                            -- 固定速度
                            local speed = 30
                            -- 需要时间
                            local time = length/speed
                            -- 文字移动，跑马灯效果
                            local moveBy = CCMoveBy:create(time,ccp(-xLength,-yLength))
                            if G_getCurChoseLanguage()=="ar" then
                                moveBy = CCMoveBy:create(time,ccp(xLength,yLength))
                                newsLb:setAnchorPoint(ccp(1,0.5))
                                if wType==4 then -- 指挥中心头顶led文字位置特殊处理
                                    -- 文字复位
                                    newsLb:setPosition(ccp(0,15))
                                else
                                    newsLb:setPosition(ccp(0,40))
                                end
                            end
                            -- 移动结束，复位
                            local function resetPosFunc()
                                if newsLb then
                                    if G_getCurChoseLanguage()=="ar" then
                                        if wType==4 then -- 指挥中心头顶led文字位置特殊处理
                                            -- 文字复位
                                            newsLb:setPosition(ccp(0,15))
                                        else
                                            -- 文字复位
                                            newsLb:setPosition(ccp(0,40))
                                        end
                                    else
                                        newsLb:setPosition(ccp(self.specialIcon:getContentSize().width,self.specialIcon:getContentSize().height-10))
                                    end
                                end
                            end
                            local callFunc = CCCallFunc:create(resetPosFunc)
                            local seq = CCSequence:createWithTwoActions(moveBy,callFunc)
                            local repeatForever = CCRepeatForever:create(seq)
                            newsLb:runAction(repeatForever)
                        end
                        return cell
                    elseif fn=="ccTouchBegan" then
                        return true
                    elseif fn=="ccTouchMoved" then
                    elseif fn=="ccTouchEnded" then
                    end
                end
                local hd= LuaEventHandler:createHandler(callBack)
                self.tvHeader=LuaCCTableView:createWithEventHandler(hd,viewSize,nil)
                self.tvHeader:setTableViewTouchPriority(9999)
                self.tvHeader:setPosition(ccp(9,0))
                self.tvHeader:setTag(101)
                self.specialIcon:addChild(self.tvHeader)
            else
                self.tvHeader:reloadData()
            end
        end
    else
        if self.specialIcon and self.specialIcon:isVisible()==true then
            self.specialIcon:setVisible(false)
        end
    end
end

function baseBuilding:getBuildAnimy()
  local time = 0.07
  local rotate1=CCRotateTo:create(time, 30)
  local rotate2=CCRotateTo:create(time, -30)
  local rotate3=CCRotateTo:create(time, 20)
  local rotate4=CCRotateTo:create(time, -20)
  local rotate5=CCRotateTo:create(time, 0)

  local delay=CCDelayTime:create(1)
  local acArr=CCArray:create()
  acArr:addObject(rotate1)
  acArr:addObject(rotate2)
  acArr:addObject(rotate3)
  acArr:addObject(rotate4)
  acArr:addObject(rotate5)
  acArr:addObject(delay)
  local seq=CCSequence:create(acArr)
  local repeatForever=CCRepeatForever:create(seq)
  return repeatForever
end

function baseBuilding:addMainBuildAnimateForSkin1(posX,posY)
    if self.parent.animBatchNodeForSkin ~= nil then
        local animArr,stIndex,frame,animation,sp,actionArr,seq
        sp = CCSprite:createWithSpriteFrameName("mbfs1_nlhxdb.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10.5,posY+82.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>28 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,28 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_sthx_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_sthx_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_sthx_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-12.5,posY+82.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>4 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,4 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_wl_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_wl_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_wl_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-20.5,posY-68.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        sp = CCSprite:createWithSpriteFrameName("mbfs1_dbgq.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10.5,posY+114.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        actionArr = CCArray:create()
        actionArr:addObject(CCFadeTo:create(1, 0))
        actionArr:addObject(CCFadeTo:create(1, 255))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        animArr = CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>28 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,28 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_nlhx_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_nlhx_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_nlhx_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10.5,posY+82.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>7 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,7 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_zlh_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_zlh_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_zlh_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10.5,posY+83.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.15)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>27 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,27 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_hxblsg_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_hxblsg_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        sp = CCSprite:createWithSpriteFrameName("mbfs1_hxblsg_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-11.5,posY+32.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        seq=CCSequence:createWithTwoActions(CCAnimate:create(animation),CCDelayTime:create(1))
        sp:runAction(CCRepeatForever:create(seq))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>4 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,4 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_wlgy_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_wlgy_"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs1_wlgy_"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-19.5,posY-67.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        actionArr = CCArray:create()
        actionArr:addObject(CCAnimate:create(animation))
        actionArr:addObject(CCFadeTo:create(1.13, 0))
        actionArr:addObject(CCFadeTo:create(1.2, 255))
        actionArr:addObject(CCDelayTime:create(1.73))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs1_srq.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-8.5,posY+4.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:setOpacity(0)
        actionArr = CCArray:create()
        actionArr:addObject(CCFadeTo:create(1.33, 255))
        actionArr:addObject(CCFadeTo:create(1.86, 0))
        actionArr:addObject(CCDelayTime:create(0.5))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        local function zbnlRepeatFun(sp) 
            local zbnlAnimArr=CCArray:create()
            local zbnlFrame
            for kk=1,8 do
                zbnlFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_zbnl_"..kk..".png")
                if zbnlFrame then
                   zbnlAnimArr:addObject(zbnlFrame)
                end
            end
            local zbnlAnimation=CCAnimation:createWithSpriteFrames(zbnlAnimArr)
            zbnlAnimation:setDelayPerUnit(0.07)
            sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCAnimate:create(zbnlAnimation),CCDelayTime:create(3.26))))
            zbnlAnimArr = nil
            zbnlFrame = nil
            zbnlAnimation = nil
        end
        sp = CCSprite:createWithSpriteFrameName("mbfs1_zbnl_1.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-70.5,posY-39.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(2),CCCallFuncN:create(zbnlRepeatFun)))
        
        local function ybnlRepeatFun(sp)
            local ybnlAnimArr=CCArray:create()
            local ybnlFrame   
            for kk=1,12 do
                ybnlFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_ybnl_"..kk..".png")
                if ybnlFrame then
                   ybnlAnimArr:addObject(ybnlFrame)
                end
            end
            local ybnlAnimation=CCAnimation:createWithSpriteFrames(ybnlAnimArr)
            ybnlAnimation:setDelayPerUnit(0.07)
            sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCAnimate:create(ybnlAnimation),CCDelayTime:create(3.7))))
            
            ybnlAnimArr = nil
            ybnlFrame = nil
            ybnlAnimation = nil
        end
        sp = CCSprite:createWithSpriteFrameName("mbfs1_ybnl_1.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+25.5,posY-47.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.4),CCCallFuncN:create(ybnlRepeatFun)))
        
        local delay = {0.6,2.26,1,3}
        local maxLen = {6,8,9,5}
        local xdPosTb = {{59.5,-48.5},{29.5,-34.5},{-12.5,-34.5},{-41.5,-49.5}}
        local ckPosTb = {{83.5,-27.5},{48.5,-5.5},{-13.5,-1.5},{-59.5,-22.5}}
        local xdTb = {}
        local function xdAnimate(sp)
            if sp then
                local ckIndex = sp:getTag() - 100
                if xdTb[ckIndex] then
                    xdTb[ckIndex]:stopAllActions()
                    xdTb[ckIndex]:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(0.15, 255),CCFadeTo:create(0.53, 0)))
                end
            end
        end
        local function repeatAnimate(sp)
            if sp then
                local ckIndex = sp:getTag() - 100
                animArr=CCArray:create()
                for kk=1,maxLen[ckIndex] do
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs1_ck_"..ckIndex.."_"..kk..".png")
                    if frame then
                       animArr:addObject(frame)
                    end
                end
                animation=CCAnimation:createWithSpriteFrames(animArr)
                animation:setDelayPerUnit(0.07)
                actionArr = CCArray:create()
                actionArr:addObject(CCAnimate:create(animation))
                actionArr:addObject(CCFadeTo:create(0.15, 255*0.4))
                actionArr:addObject(CCFadeTo:create(0.15, 255*0.9))
                actionArr:addObject(CCFadeTo:create(0.15, 255*0.4))
                actionArr:addObject(CCFadeTo:create(0.15, 255*0.7))
                actionArr:addObject(CCFadeTo:create(0.3, 0))
                actionArr:addObject(CCCallFuncN:create(xdAnimate))
                actionArr:addObject(CCDelayTime:create(3.69))
                actionArr:addObject(CCFadeTo:create(0.01, 255))
                sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
            end
        end
        for i=1,4 do
            sp = CCSprite:createWithSpriteFrameName("mbfs1_xd.png")
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setPosition(ccp(posX-xdPosTb[i][1],posY-xdPosTb[i][2]))
            self.parent.animBatchNodeForSkin:addChild(sp)
            sp:setBlendFunc(blendFunc)
            sp:setOpacity(0)
            xdTb[i] = sp

            sp = CCSprite:createWithSpriteFrameName("mbfs1_ck_"..i.."_1.png")
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setPosition(ccp(posX-ckPosTb[i][1],posY-ckPosTb[i][2]))
            self.parent.animBatchNodeForSkin:addChild(sp)
            sp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(delay[i]),CCCallFuncN:create(repeatAnimate)))
            sp:setTag(100+i)
        end
        
        local hsddTb = {{255,0,11.5,58.5},{0,255,21.5,55.5}}
        for i=1,2 do
            sp = CCSprite:createWithSpriteFrameName("mbfs1_hsdd"..i..".png")
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setPosition(ccp(posX-hsddTb[i][3],posY-hsddTb[i][4]))
            self.parent.animBatchNodeForSkin:addChild(sp)
            sp:setBlendFunc(blendFunc)
            sp:setOpacity(hsddTb[i][1])
            sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(1, hsddTb[i][2]),CCFadeTo:create(1, hsddTb[i][1]))))
        end
        
        sp = CCSprite:createWithSpriteFrameName("mbfs1_zxgy.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-127.5,posY-57.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(1, 0),CCFadeTo:create(1, 255))))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs1_zjmddg.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-21.5,posY-86.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:setOpacity(0)
        sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(1, 255),CCFadeTo:create(1, 0))))
    end
end


function baseBuilding:addMainBuildAnimateForSkin2(posX,posY)
    if self.parent.animBatchNodeForSkin ~= nil then
        local animArr,stIndex,frame,animation,sp,actionArr,seq
        local blendFunc=ccBlendFunc:new()
        blendFunc.src=GL_SRC_ALPHA
        blendFunc.dst=GL_ONE
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>16 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,16 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_top"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_top"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        sp = CCSprite:createWithSpriteFrameName("mbfs2_top"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-8,posY+145.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>8 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,8 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_cm"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_cm"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs2_cm"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+124,posY+38))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.125)
        sp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_topfgq.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-6,posY+109.3))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        sp:setOpacity(255 * 0.4)
        local delay1 = CCDelayTime:create(1.3)
        local fade1 = CCFadeTo:create(0.14, 255*0.5)
        local delay2 = CCDelayTime:create(0.07)
        local fade2 = CCFadeTo:create(0.14, 255*0.3)
        local fade3 = CCFadeTo:create(0.14, 255*0.65)
        local fade4 = CCFadeTo:create(0.33, 255*0.4)
        actionArr = CCArray:create()
        actionArr:addObject(delay1)
        actionArr:addObject(fade1)
        actionArr:addObject(delay2)
        actionArr:addObject(fade2)
        actionArr:addObject(fade3)
        actionArr:addObject(fade4)
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>16 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,16 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_dhhs"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_dhhs"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs2_dhhs"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+19,posY-86.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCDelayTime:create(0.85),CCAnimate:create(animation))))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>17 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,17 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_hbss"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_hbss"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs2_hbss"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-8.5,posY+27.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCDelayTime:create(0.81))))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_ldb.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-8.5,posY+11))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(1, 255*0.3),CCFadeTo:create(1, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        animArr=CCArray:create()
        stIndex = math.ceil((deviceHelper:getRandom()/100)*9)
        if stIndex>16 or stIndex < 1  then
            stIndex=1
        end
        for kk=stIndex+1,16 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_lanHu"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        for kk=1,stIndex do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mbfs2_lanHu"..kk..".png")
            if frame then
               animArr:addObject(frame)
            end
        end

        sp = CCSprite:createWithSpriteFrameName("mbfs2_lanHu"..stIndex..".png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-10,posY-30.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.07)
        actionArr = CCArray:create()
        actionArr:addObject(CCAnimate:create(animation))
        actionArr:addObject(CCFadeTo:create(0.44, 255*0.8))
        actionArr:addObject(CCFadeTo:create(0.44, 255))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_slg.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-7,posY+26.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(0.5, 255*0.5),CCFadeTo:create(0.5, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_zxd.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-19,posY-140.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(1, 255*0.4),CCFadeTo:create(1, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_zxs.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-62,posY-104))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(0.5, 255*0.4),CCFadeTo:create(0.5, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_yds.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+111.5,posY-124.5))
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(1, 255*0.4),CCFadeTo:create(1, 255))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_mxd.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+88.3,posY-93.8))
        sp:setOpacity(0)
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        seq=CCSequence:createWithTwoActions(CCFadeTo:create(0.5, 255),CCFadeTo:create(0.5, 0))
        sp:runAction(CCRepeatForever:create(seq))
        
        sp = CCSprite:createWithSpriteFrameName("mbfs2_cxleft.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-33,posY+77.5))
        sp:setOpacity(0)
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(0.5))
        actionArr:addObject(CCFadeTo:create(0.5, 255))
        actionArr:addObject(CCFadeTo:create(0.5, 0))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))

        sp = CCSprite:createWithSpriteFrameName("mbfs2_cxcenter.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX-11,posY+75))
        sp:setOpacity(0)
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        actionArr = CCArray:create()
        actionArr:addObject(CCFadeTo:create(0.5, 255))
        actionArr:addObject(CCFadeTo:create(0.5, 0))
        actionArr:addObject(CCDelayTime:create(1))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))

        sp = CCSprite:createWithSpriteFrameName("mbfs2_cxright.png")
        sp:setAnchorPoint(ccp(0.5,0.5))
        sp:setPosition(ccp(posX+12,posY+75.5))
        sp:setOpacity(0)
        self.parent.animBatchNodeForSkin:addChild(sp)
        sp:setBlendFunc(blendFunc)
        actionArr = CCArray:create()
        actionArr:addObject(CCDelayTime:create(1))
        actionArr:addObject(CCFadeTo:create(0.5, 255))
        actionArr:addObject(CCFadeTo:create(0.5, 0))
        sp:runAction(CCRepeatForever:create(CCSequence:create(actionArr)))
        
        local xddTb = {{-7.5,9.9},{-7.5,-2},{-7.5,-13.9},{21,27.4},{18.4,-13.4}}
        local function xdRepeatFun(sp)
            if sp then
                local xdArr = CCArray:create()
                xdArr:addObject(CCFadeTo:create(0.2, 255))
                xdArr:addObject(CCFadeTo:create(0.2, 0))
                xdArr:addObject(CCDelayTime:create(2))
                sp:runAction(CCRepeatForever:create(CCSequence:create(xdArr)))
            end
        end
        for i=1,5 do
            sp = CCSprite:createWithSpriteFrameName("mbfs2_xdd.png")
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setPosition(ccp(posX+xddTb[i][1],posY+xddTb[i][2]))
            sp:setOpacity(0)
            self.parent.animBatchNodeForSkin:addChild(sp)
            sp:setBlendFunc(blendFunc)
            sp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create((i-1)*0.2),CCCallFuncN:create(xdRepeatFun)))
        end
    end
end

--4周年ui
function baseBuilding:addMainBuildAnimateFor4year(_posX,_posY)
    self.spTb_4year = {}

    local centerX,centerY = 196.5,173--建筑图片中心点
    local pointX = centerX - 183
    local pointY = 88.5 - centerY
    local iconSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_icon_12.png")
    iconSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(iconSp,self.animOrder+1)
    table.insert(self.spTb_4year,iconSp)
    local iconArr = CCArray:create()
    for i=1,12 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mainBuild_v4_icon_"..i..".png")
        if frame then
           iconArr:addObject(frame)
        end
    end
    local iconAnimation=CCAnimation:createWithSpriteFrames(iconArr)
    iconAnimation:setDelayPerUnit(0.13)
    iconSp:runAction(CCRepeatForever:create(CCAnimate:create(iconAnimation)))
     
    pointX = centerX - 218
    pointY = 194.5 - centerY

    local doorSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_door.png")
    doorSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(doorSp,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    doorSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,doorSp)
    doorSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(1.2, 255*0.2),CCFadeTo:create(1.2, 255))))

    local totalTime = 8*0.26 + 1.2--一系列动画总时间
    for i=1,9 do
        local pointSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_point_"..i..".png")
        pointSp:setPosition(_posX-pointX,_posY-pointY)
        self.parent.sceneSp:addChild(pointSp,self.animOrder)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        pointSp:setBlendFunc(blendFunc)
        table.insert(self.spTb_4year,pointSp)
        pointSp:setOpacity(0)
        
        local waitTime = (i-1)*0.26
        local pointArr = CCArray:create()
        pointArr:addObject(CCDelayTime:create(waitTime))
        pointArr:addObject(CCFadeTo:create(0.2, 255))
        pointArr:addObject(CCFadeTo:create(1, 0))
        pointArr:addObject(CCDelayTime:create(totalTime - waitTime))
        pointSp:runAction(CCRepeatForever:create(CCSequence:create(pointArr)))
    end
    

    pointX = centerX - 123
    pointY = 194.5 - centerY

    local lightSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_light_12.png")
    lightSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(lightSp,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    lightSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,lightSp)
    local lightArr = CCArray:create()
    for i=1,12 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mainBuild_v4_light_"..i..".png")
        if frame then
           lightArr:addObject(frame)
        end
    end
    local lightAnimation=CCAnimation:createWithSpriteFrames(lightArr)
    lightAnimation:setDelayPerUnit(0.07)
    lightSp:runAction(CCRepeatForever:create(CCAnimate:create(lightAnimation)))

    pointX = centerX - 311
    pointY = 102.5 - centerY
    local lightSp2 = CCSprite:createWithSpriteFrameName("mainBuild_v4_light_12.png")
    lightSp2:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(lightSp2,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    lightSp2:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,lightSp2)
    local lightArr2 = CCArray:create()
    for i=1,12 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mainBuild_v4_light_"..i..".png")
        if frame then
           lightArr2:addObject(frame)
        end
    end
    local lightAnimation2=CCAnimation:createWithSpriteFrames(lightArr2)
    lightAnimation2:setDelayPerUnit(0.07)
    lightSp2:runAction(CCRepeatForever:create(CCAnimate:create(lightAnimation2)))

    pointX = centerX - 183
    pointY = 88.5 - centerY
    local backSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_light_back.png")
    backSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(backSp,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    backSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,backSp)
    backSp:runAction(CCRepeatForever:create(CCRotateTo:create(18, 720)))
    
    local backSp2 = CCSprite:createWithSpriteFrameName("mainBuild_v4_light_back.png")
    backSp2:setScale(0.7)
    backSp2:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(backSp2,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    backSp2:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,backSp2)
    backSp2:runAction(CCRepeatForever:create(CCRotateTo:create(18, -720)))

    pointX = centerX - 144
    pointY = 49 - centerY
    local fgSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_light_fg.png")
    fgSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(fgSp,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    fgSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,fgSp)
    fgSp:setOpacity(255*0.2)
    fgSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(0.8, 255),CCFadeTo:create(0.8, 255*0.2))))
    
    pointX = centerX - 183
    pointY = 88.5 - centerY
    local rainbowSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_light_rainbow.png")
    rainbowSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(rainbowSp,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    rainbowSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,rainbowSp)
    rainbowSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCScaleTo:create(0.8,1.25),CCScaleTo:create(0.8,1))))
    
    pointX = centerX - 89.5
    pointY = 29.5 - centerY
    local windowSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_light_window.png")
    windowSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(windowSp,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    windowSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,windowSp)
    windowSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(0.8, 255*0.2),CCFadeTo:create(0.8, 255))))

    pointX = centerX - 126
    pointY = 93 - centerY
    local lightDownSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_lightDown_16.png")
    lightDownSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(lightDownSp,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    lightDownSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,lightDownSp)
    local lightDownArr = CCArray:create()
    for i=1,16 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mainBuild_v4_lightDown_"..i..".png")
        if frame then
           lightDownArr:addObject(frame)
        end
    end
    local lightDownAnimation=CCAnimation:createWithSpriteFrames(lightDownArr)
    lightDownAnimation:setDelayPerUnit(0.07)
    lightDownSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCAnimate:create(lightDownAnimation),CCDelayTime:create(0.5))))

    pointX = centerX - 140
    pointY = 69.5 - centerY
    local lightUpSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_lightUp_12.png")
    lightUpSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(lightUpSp,self.animOrder)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    lightUpSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,lightUpSp)
    local lightUpArr = CCArray:create()
    for i=1,12 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mainBuild_v4_lightUp_"..i..".png")
        if frame then
           lightUpArr:addObject(frame)
        end
    end
    local lightUpAnimation=CCAnimation:createWithSpriteFrames(lightUpArr)
    lightUpAnimation:setDelayPerUnit(0.07)
    lightUpSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCAnimate:create(lightUpAnimation),CCDelayTime:create(0.8))))

    pointX = centerX - 187
    pointY = 88.5 - centerY
    local starSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_star_12.png")
    starSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(starSp,self.animOrder+3)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    starSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,starSp)
    local starArr = CCArray:create()
    for i=1,12 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mainBuild_v4_star_"..i..".png")
        if frame then
           starArr:addObject(frame)
        end
    end
    local starAnimation=CCAnimation:createWithSpriteFrames(starArr)
    starAnimation:setDelayPerUnit(0.07)
    starSp:runAction(CCRepeatForever:create(CCAnimate:create(starAnimation)))

     
    pointX = centerX - 184.5
    pointY = 102.5 - centerY
    local downSp = CCSprite:createWithSpriteFrameName("mainBuild_v4_light_down.png")
    downSp:setPosition(_posX-pointX,_posY-pointY)
    self.parent.sceneSp:addChild(downSp,self.animOrder+2)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_SRC_ALPHA
    blendFunc.dst = GL_ONE
    downSp:setBlendFunc(blendFunc)
    table.insert(self.spTb_4year,downSp)

    local posCfg = {
        ccp(_posX - (centerX - 42.5),_posY - (40 - centerY)),
        ccp(_posX - ((centerX - 149)),_posY - (10.5 - centerY)),
        ccp(_posX - ((centerX + 3.5)),_posY - (117 - centerY)),
        ccp(_posX - (centerX - 189.5), _posY - (51 - centerY)),
        ccp(_posX - (centerX + 5), _posY - (54.5 - centerY)),
        ccp(_posX - (centerX - 102.5), _posY - (11 - centerY))
    }
    local timeCfg = {0,0.2,0.13,0.19,0.21,0.2}--{0,0.2,0.33,0.52,0.73,0.93}
    local lihuaCfg = {{"hong","huang","lan","hong","huang","lan"},
                      {"huang","lan","hong","huang","lan","hong"},
                      {"lan","hong","huang","lan","hong","huang"}
                     }
    local lihuaIndex = 1
    local turnIndex = 1
    local function playLiHua()
        -- print("~~~~~~~~~playLiHua: ", lihuaIndex, turnIndex)
        if self.spTb_4year and self.parent and self.parent.sceneSp then
            local lihuaType = lihuaCfg[turnIndex][lihuaIndex]
            local lihuaSp = CCSprite:createWithSpriteFrameName("worldCup_lihua_"..lihuaType.."0.png")
            lihuaSp:setAnchorPoint(ccp(0.5,0.5))
            lihuaSp:setPosition(posCfg[lihuaIndex])
            lihuaSp:setScale(0.9)
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            lihuaSp:setBlendFunc(blendFunc)

            local animArr=CCArray:create()
            for kk=0,19 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("worldCup_lihua_"..lihuaType..kk..".png")
                if frame then
                    animArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(animArr)
            animation:setDelayPerUnit(0.067)
            local function removeFun( ... )
                if lihuaSp and lihuaSp:getParent() then
                    lihuaSp:stopAllActions()
                    lihuaSp:removeFromParentAndCleanup(true)
                    lihuaSp = nil
                end
            end
            lihuaSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(animation),CCCallFuncN:create(removeFun)))
            self.parent.sceneSp:addChild(lihuaSp,1900)
            if lihuaIndex == 6 then
                if turnIndex == 3 then--重新开始
                    turnIndex = 1
                    lihuaIndex = 1
                else--继续下一轮
                    turnIndex = turnIndex + 1
                    lihuaIndex = 1
                end
            else--继续当前所在轮的下一个
                lihuaIndex = lihuaIndex + 1
            end 
        end
    end
    local lihuaArr = CCArray:create()
    for i=1,SizeOfTable(lihuaCfg) do
        for j=1,SizeOfTable(lihuaCfg[i]) do
            if j > 1 then
                lihuaArr:addObject(CCDelayTime:create(timeCfg[j]))
            end
            lihuaArr:addObject(CCCallFuncN:create(playLiHua))
        end
        lihuaArr:addObject(CCDelayTime:create(3))--每一波礼花间隔时间约为6秒
    end
    downSp:runAction(CCRepeatForever:create(CCSequence:create(lihuaArr)))
end

--5周年ui
function baseBuilding:addMainBuildAnimateFor5year(_posX,_posY,effScale)
    self.spTb_5year = {}

    local iconSp = CCSprite:createWithSpriteFrameName("1_00000.png")
    if effScale then
        iconSp:setScale(effScale)
    end

    iconSp:setPosition(_posX, _posY)
    self.parent.sceneSp:addChild(iconSp,self.animOrder)
    table.insert(self.spTb_5year,iconSp)
    local iconArr = CCArray:create()
    for i=0, 9 do
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("1_0000"..i..".png")
        if frame then
           iconArr:addObject(frame)
        end
    end
    local iconAnimation=CCAnimation:createWithSpriteFrames(iconArr)
    iconAnimation:setDelayPerUnit(0.1)
    iconSp:runAction(CCRepeatForever:create(CCAnimate:create(iconAnimation)))
    G_setBlendFunc(iconSp, GL_SRC_ALPHA, GL_ONE)

    local icon5Sp = CCSprite:createWithSpriteFrameName("icon6_13.png")
    icon5Sp:setPosition(_posX, _posY)
    if effScale then
        icon5Sp:setScale(effScale)
    end
    self.parent.sceneSp:addChild(icon5Sp,self.animOrder)
    table.insert(self.spTb_5year,icon5Sp)
    local icon5Arr = CCArray:create()
    for i=2, 13 do
        -- local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("icon6_"..i..".png")
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("icon7_"..i..".png")
        if frame then
           icon5Arr:addObject(frame)
        end
    end
    local icon5Animation=CCAnimation:createWithSpriteFrames(icon5Arr)
    icon5Animation:setDelayPerUnit(0.1)
    icon5Sp:runAction(CCRepeatForever:create(CCAnimate:create(icon5Animation)))
    -- G_setBlendFunc(icon5Sp, GL_SRC_ALPHA, GL_ONE)
end

--当移动某资源矿点建筑时选择所有的资源矿点 boxType 0 待选  1待移动
function baseBuilding:addMoveBoxForResBuilding()
    self:removeMoveBoxForResBuilding()
    local movingBID = buildingVoApi:getMovingBuildId()
    if movingBID and self.buildSp and self.bid >= 16 and self.bid <= 45 then
        self.moveSp = CCSprite:createWithSpriteFrameName(self.bid == movingBID and "di_kuai_yellow.png" or "di_kuai_green.png")
        self.moveSp:setAnchorPoint(ccp(0.5,0.5))
        local bType = self:getType()
        if bType == -1 then--空地
            self.moveSp:setPosition(self.buildSp:getPositionX(),self.buildSp:getPositionY())
        else
            local _posX,_posY=homeCfg:getBuildingPosById(self.bid)
            self.moveSp:setPosition(_posX,_posY)
        end
        self.parent.sceneSp:addChild(self.moveSp,1998)
    end
end

function baseBuilding:removeMoveBoxForResBuilding()
    if self.moveSp then
        self.moveSp:removeFromParentAndCleanup(true)
        self.moveSp = nil
    end
end

function baseBuilding:addInfoStationAnim(stIndex,playSpeed)
    if self.buildAnimSp==nil then
        do return end
    end

    local function addLight(lightStr)
        local lightSp1 = CCSprite:createWithSpriteFrameName(lightStr..".png")
        lightSp1:setAnchorPoint(ccp(0.5,0.5))
        lightSp1:setPosition(G_getC(self.buildAnimSp))
        self.buildAnimSp:addChild(lightSp1,1)

        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_ONE
        blendFunc.dst = GL_ONE
        lightSp1:setBlendFunc(blendFunc)

        local fade1 = CCFadeTo:create(1,55)
        local fade2 = CCFadeTo:create(1,255)
        local seq = CCSequence:createWithTwoActions(fade1,fade2)
        local repeatEver = CCRepeatForever:create(seq)
        lightSp1:runAction(repeatEver)
    end

    local function addEff(effStr, effNum)
        local lightSp1 = CCSprite:createWithSpriteFrameName(effStr.."1.png")
        lightSp1:setAnchorPoint(ccp(0.5,0.5))
        lightSp1:setPosition(G_getC(self.buildAnimSp))
        self.buildAnimSp:addChild(lightSp1,1)

        local lightAnimArr = CCArray:create()
        for kk=stIndex,effNum do
            local lightNameStr=effStr..kk..".png"
            local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
            if lightFrame then
                lightAnimArr:addObject(lightFrame)
            end
        end
        for kk=0,stIndex-1 do
            local lightNameStr=effStr..kk..".png"
            local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
            if lightFrame then
                lightAnimArr:addObject(lightFrame)
            end
        end

        local lightAnimation=CCAnimation:createWithSpriteFrames(lightAnimArr)
        lightAnimation:setDelayPerUnit(playSpeed)
        local lightAnimate=CCAnimate:create(lightAnimation)
        local lightRepeatForever=CCRepeatForever:create(lightAnimate)
        lightSp1:runAction(lightRepeatForever)
    end
    addEff("infostation_eff4_", 31)
    addEff("infostation_eff3_", 10)
    addEff("infostation_eff2_", 8)


    addLight("infostation_deng1")
    addLight("infostation_deng2")
    addLight("infostation_deng3")
    addLight("infostation_box")
end

function baseBuilding:addDormitoryAnim(stIndex,playSpeed)
    if self.buildAnimSp==nil then
        do return end
    end
    --雷达
    G_addOneEff(self.buildAnimSp,ccp(0,0),25,"dormitory_ld1_",{anchorCcp=ccp(0,0),playTb={1,2,3,4,5,6,7,8,9,10,11,12,13,12,11,10,9,8,7,6,5,4,3,2,1},blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addOneEff(self.buildAnimSp,ccp(0,0),25,"dormitory_ld2_",{anchorCcp=ccp(0,0),playTb={1,2,3,4,5,6,7,8,9,10,11,12,13,12,11,10,9,8,7,6,5,4,3,2,1},blendInfo={GL_SRC_ALPHA,GL_ONE}})

    --树
    G_addOneEff(self.buildAnimSp,ccp(0,0),13,"dormitory_tree_",{anchorCcp=ccp(0,0),blendInfo={GL_SRC_ALPHA,GL_ONE}})

    --旋转门
    G_addOneEff(self.buildAnimSp,ccp(0,0),13,"dormitory_xzm",{anchorCcp=ccp(0,0),blendInfo={GL_SRC_ALPHA,GL_ONE}})

    --泳池水波
    G_addOneEff(self.buildAnimSp,ccp(0,0),10,"dormitory_ycsb",{anchorCcp=ccp(0,0),blendInfo={GL_SRC_ALPHA,GL_ONE}})

    --火烈鸟
    local hln1 = G_addSp(self.buildAnimSp,ccp(80.5,G_getH(self.buildAnimSp)-255),"dormitory_hln1.png",{anchorCcp=ccp(0.5,0.5)})
    local move1_1 = CCMoveBy:create(1,CCPointMake(0,-2))
    local move1_2 = CCMoveBy:create(1,CCPointMake(0,2))
    local rot1_1 = CCRotateTo:create(0.5,1.5)
    local rot1_2 = CCRotateTo:create(1,-1)
    local rot1_3 = CCRotateTo:create(0.5,-2)
    local rotarr1 = CCArray:create()
    rotarr1:addObject(rot1_1)
    rotarr1:addObject(rot1_2)
    rotarr1:addObject(rot1_3)
    local move1 = CCSequence:createWithTwoActions(move1_1,move1_2)
    local rot1 = CCSequence:create(rotarr1)
    local spw1 = CCSpawn:createWithTwoActions(move1,rot1)
    local act1 = CCRepeatForever:create(spw1)
    hln1:runAction(act1)
    local hln2 = G_addSp(self.buildAnimSp,ccp(123,G_getH(self.buildAnimSp)-252),"dormitory_hln1.png",{anchorCcp=ccp(0.5,0.5)})
    local move2_1 = CCMoveBy:create(1,CCPointMake(0,-2))
    local move2_2 = CCMoveBy:create(1,CCPointMake(0,2))
    local rot2_1 = CCRotateTo:create(0.5,-1.5)
    local rot2_2 = CCRotateTo:create(1,1)
    local rot2_3 = CCRotateTo:create(0.5,2)
    local rotarr2 = CCArray:create()
    rotarr2:addObject(rot2_1)
    rotarr2:addObject(rot2_2)
    rotarr2:addObject(rot2_3)
    local move2 = CCSequence:createWithTwoActions(move2_1,move2_2)
    local rot2 = CCSequence:create(rotarr2)
    local spw2 = CCSpawn:createWithTwoActions(move2,rot2)
    local act2 = CCRepeatForever:create(spw2)
    hln2:runAction(act2)

    --跳水
    local person1 = G_addSp(self.buildAnimSp,ccp(38,G_getH(self.buildAnimSp)-282),"dormitory_diveEff1.png",{anchorCcp=ccp(0.5,0.5)})
    local del1_1 = CCDelayTime:create(10.5)
    local sh1 = G_addSp(self.buildAnimSp,ccp(22,G_getH(self.buildAnimSp)-311),"dormitory_sh1.png",{anchorCcp=ccp(0.5,0.5)})
    local del1_2 = CCDelayTime:create(1.5)
    local del1_3 = CCDelayTime:create(9.5)
    local p1FadeIn = CCFadeIn:create(0.01)
    local anim = G_getImageSequenceAnimate("dormitory_diveEff",1,15,0.1)
    local p1FadeOut = CCFadeOut:create(0.01)
    local p1Arr = CCArray:create()
    p1Arr:addObject(p1FadeIn)
    p1Arr:addObject(anim)
    p1Arr:addObject(p1FadeOut)
    p1Arr:addObject(del1_1)
    local seq1_1 = CCSequence:create(p1Arr)
    person1:runAction(CCRepeatForever:create(seq1_1))
    local animArr1 = CCArray:create()
    animArr1:addObject(del1_2)
    local s1FadeIn = CCFadeIn:create(0.01)
    animArr1:addObject(s1FadeIn)
    animArr1:addObject(G_getImageSequenceAnimate("dormitory_sh",1,10,0.1))
    local s1FadeOut = CCFadeOut:create(0.01)
    animArr1:addObject(s1FadeOut)
    animArr1:addObject(del1_3)
    local seq1_2 = CCSequence:create(animArr1)
    sh1:runAction(CCRepeatForever:create(seq1_2))

    local person2 = G_addSp(self.buildAnimSp,ccp(60,G_getH(self.buildAnimSp)-294),"dormitory_diveEff1.png",{anchorCcp=ccp(0.5,0.5)})
    local del2_1 = CCDelayTime:create(1.5)
    local del2_2 = CCDelayTime:create(9)
    local sh2 = G_addSp(self.buildAnimSp,ccp(43,G_getH(self.buildAnimSp)-323),"dormitory_sh1.png",{anchorCcp=ccp(0.5,0.5)})
    local del2_3 = CCDelayTime:create(3)
    local del2_4 = CCDelayTime:create(8)
    local p2FadeIn = CCFadeIn:create(0.01)
    local anim2 = G_getImageSequenceAnimate("dormitory_diveEff",1,15,0.1)
    local p2FadeOut = CCFadeOut:create(0.01)
    local animArr = CCArray:create()
    animArr:addObject(del2_1)
    animArr:addObject(p2FadeIn)
    animArr:addObject(anim2)
    animArr:addObject(p2FadeOut)
    animArr:addObject(del2_2)
    -- local seq2_1 = CCSequence:createWithTwoActions(func1_1,del1_1)
    local seq2_1 = CCSequence:create(animArr)
    person2:runAction(CCRepeatForever:create(seq2_1))
    local animArr2 = CCArray:create()
    animArr2:addObject(del2_3)
    local s2FadeIn = CCFadeIn:create(0.01)
    animArr2:addObject(s2FadeIn)
    animArr2:addObject(G_getImageSequenceAnimate("dormitory_sh",1,10,0.1))
    local s2FadeOut = CCFadeOut:create(0.01)
    animArr2:addObject(s2FadeOut)
    animArr2:addObject(del2_4)
    local seq2_2 = CCSequence:create(animArr2)
    sh2:runAction(CCRepeatForever:create(seq2_2))
end

function baseBuilding:addWarTechAnim(playSpeed)
    if self.buildAnimSp==nil then
        do return end
    end
    G_addOneEff(self.buildAnimSp, ccp(G_getW(self.buildAnimSp)/2, G_getH(self.buildAnimSp)/2), 3, "warTech_buildEff2_", {delay=playSpeed, childNum = 1, startIdx=0, isblend=false})
end

function baseBuilding:addStrategyCenterAnim()
    if self.buildAnimSp==nil then
        do return end
    end
    G_addOneEff(self.buildAnimSp, ccp(G_getW(self.buildAnimSp)/2, G_getH(self.buildAnimSp)/2), 16, "strategyCenter_build_eff_ld_", {delay=2 / 16, childNum = 1,isblend=false})
    G_addOneEff(self.buildAnimSp, ccp(G_getW(self.buildAnimSp)/2, G_getH(self.buildAnimSp)/2), 10, "strategyCenter_build_eff_gl_", {delay=2 / 10, childNum = 1,isblend=false})
end

function baseBuilding:addShipFormationAnim()
    if self.buildAnimSp==nil then
        do return end
    end
    G_addOneEff(self.buildAnimSp, ccp(G_getW(self.buildAnimSp)/2, G_getH(self.buildAnimSp)/2), 15, "shipformation_eff_g1_", {delay=0.2, childNum = 1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addOneEff(self.buildAnimSp, ccp(G_getW(self.buildAnimSp)/2, G_getH(self.buildAnimSp)/2), 10, "shipformation_eff_g2_", {delay=0.1, childNum = 1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addOneEff(self.buildAnimSp, ccp(G_getW(self.buildAnimSp)/2, G_getH(self.buildAnimSp)/2), 15, "shipformation_eff_qiu", {delay=0.2, childNum = 1,isblend=false})
    local glow3 = G_addSp(self.buildAnimSp,ccp(130, G_getH(self.buildAnimSp) - 83),"shipformation_glow3.png",{noTouch = true,childNum = 1,anchorCcp=ccp(0.5,0.5)})
    G_setBlendFunc(glow3,GL_SRC_ALPHA,GL_ONE)
    glow3:setOpacity(0)
    glow3:setScale(0.7)
    local fadeIn1=CCFadeIn:create(0.5)
    local scaleTo1=CCScaleTo:create(0.5,0.85)
    local carray1=CCArray:create()
    carray1:addObject(fadeIn1)
    carray1:addObject(scaleTo1)
    local spawn1=CCSpawn:create(carray1)

    local fadeIn2=CCFadeOut:create(0.5)
    local scaleTo2=CCScaleTo:create(0.5,1)
    local carray2=CCArray:create()
    carray2:addObject(fadeIn2)
    carray2:addObject(scaleTo2)
    local spawn2=CCSpawn:create(carray2)

    local delay=CCFadeOut:create(0.5)

    local seq=G_getActionSequence({spawn1,spawn2,delay})
    glow3:runAction(CCRepeatForever:create(seq))
end

function baseBuilding:addRelicAnim()
    if self.buildAnimSp==nil then
        do return end
    end
    local action = G_getImageSequenceAnimate("relic_buildAction",1,10,0.1,true)
    self.buildAnimSp:runAction(action)
end

function baseBuilding:addMechaBuildAnim(stIndex)
    if self.buildAnimSp==nil then
        do return end
    end

    local mechaId = mechaVoApi:getBuildShowMechaId()
    if mechaId then
        G_addSp(self.buildAnimSp, ccp(G_getW(buildAnimSp)/2, G_getH(buildAnimSp)/2), "mecha_build_"..mechaId..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    end
end

function baseBuilding:addAiAnim(stIndex,playSpeed)
    if self.buildAnimSp==nil then
        do return end
    end

    local lightSp = CCSprite:createWithSpriteFrameName("ai_build_light1.png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    lightSp:setPosition(-80,-18)
    self.buildAnimSp:addChild(lightSp,1)

    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    lightSp:setBlendFunc(blendFunc)

    local lightAnimArr = CCArray:create()
    for kk=stIndex,12 do
        local lightNameStr="ai_build_light"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end
    for kk=0,stIndex-1 do
        local lightNameStr="ai_build_light"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end

    local lightAnimation=CCAnimation:createWithSpriteFrames(lightAnimArr)
    lightAnimation:setDelayPerUnit(playSpeed)
    local lightAnimate=CCAnimate:create(lightAnimation)
    local lightRepeatForever=CCRepeatForever:create(lightAnimate)
    lightSp:runAction(lightRepeatForever)
end

function baseBuilding:addWarDirectorBuildAnim(stIndex,playSpeed)

    if self.buildAnimSp==nil then
        do return end
    end

    local lightSp = CCSprite:createWithSpriteFrameName("warDirect_actionB_0.png")
    lightSp:setAnchorPoint(ccp(0.5,0))
    lightSp:setPosition(self.buildAnimSp:getContentSize().width/2,self.buildAnimSp:getContentSize().height/2-12)
    self.buildAnimSp:addChild(lightSp,1)

    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    lightSp:setBlendFunc(blendFunc)

    local lightAnimArr = CCArray:create()
    for kk=stIndex,14 do
        local lightNameStr="warDirect_actionB_"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end
    for kk=0,stIndex-1 do
        local lightNameStr="warDirect_actionB_"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end

    local lightAnimation=CCAnimation:createWithSpriteFrames(lightAnimArr)
    lightAnimation:setDelayPerUnit(playSpeed)
    local lightAnimate=CCAnimate:create(lightAnimation)
    local lightRepeatForever=CCRepeatForever:create(lightAnimate)
    lightSp:runAction(lightRepeatForever)

    local gunBottomSp = CCSprite:createWithSpriteFrameName("warDirect_actionC.png")
    gunBottomSp:setAnchorPoint(ccp(0.5,0.5))
    gunBottomSp:setPosition(self.buildAnimSp:getContentSize().width/2+3,self.buildAnimSp:getContentSize().height/2+45)
    self.buildAnimSp:addChild(gunBottomSp,1)

    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    gunBottomSp:setBlendFunc(blendFunc)

    local gunSp = CCSprite:createWithSpriteFrameName("warDirect_actionC_0.png")
    gunSp:setAnchorPoint(ccp(0.5,0.5))
    gunSp:setPosition(getCenterPoint(gunBottomSp))
    gunBottomSp:addChild(gunSp,1)

    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    gunSp:setBlendFunc(blendFunc)

    local lightAnimArr = CCArray:create()
    for kk=stIndex,14 do
        local lightNameStr="warDirect_actionC_"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end
    for kk=0,stIndex-1 do
        local lightNameStr="warDirect_actionC_"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end

    local lightAnimation=CCAnimation:createWithSpriteFrames(lightAnimArr)
    lightAnimation:setDelayPerUnit(playSpeed)
    local lightAnimate=CCAnimate:create(lightAnimation)
    local lightRepeatForever=CCRepeatForever:create(lightAnimate)
    gunSp:runAction(lightRepeatForever)
end

function baseBuilding:addPlatWarBuildAnim(stIndex,playSpeed)

    if self.buildAnimSp==nil then
        do return end
    end

    local lightSp = CCSprite:createWithSpriteFrameName("platWar_memoryBuildFlag"..stIndex..".png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    lightSp:setPosition(self.buildAnimSp:getContentSize().width/2,self.buildAnimSp:getContentSize().height/2)
    self.buildAnimSp:addChild(lightSp,1)

    local lightAnimArr = CCArray:create()
    for kk=stIndex,8 do
        local lightNameStr="platWar_memoryBuildFlag"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end
    for kk=1,stIndex-1 do
        local lightNameStr="platWar_memoryBuildFlag"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end

    local lightAnimation=CCAnimation:createWithSpriteFrames(lightAnimArr)
    lightAnimation:setDelayPerUnit(playSpeed)
    local lightAnimate=CCAnimate:create(lightAnimation)
    local lightRepeatForever=CCRepeatForever:create(lightAnimate)
    lightSp:runAction(lightRepeatForever)

end

function baseBuilding:addSupplyShopBuildAnim(stIndex,playSpeed)
    if self.buildAnimSp==nil then
        do return end
    end

    -- 直升机
    local planSp = CCSprite:createWithSpriteFrameName("supplyShop_plane.png")
    planSp:setAnchorPoint(ccp(0.5,0.5))
    planSp:setPosition(G_getW(self.buildAnimSp)/2 - 30, G_getH(self.buildAnimSp)/2 + 90)
    self.buildAnimSp:addChild(planSp,1)

    local lightSp = CCSprite:createWithSpriteFrameName("supplyShop_propeller_"..stIndex..".png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    lightSp:setPosition(planSp:getContentSize().width/2,planSp:getContentSize().height/2)
    planSp:addChild(lightSp,1)

    local lightAnimArr = CCArray:create()
    for kk=stIndex,16 do
        local lightNameStr="supplyShop_propeller_"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end
    for kk=1,stIndex-1 do
        local lightNameStr="supplyShop_propeller_"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end

    local lightAnimation=CCAnimation:createWithSpriteFrames(lightAnimArr)
    lightAnimation:setDelayPerUnit(playSpeed)
    local lightAnimate=CCAnimate:create(lightAnimation)
    local lightRepeatForever=CCRepeatForever:create(lightAnimate)
    lightSp:runAction(lightRepeatForever)
end

function baseBuilding:addZhenshiBuildAnim(stIndex,playSpeed)
    if self.buildAnimSp==nil then
        do return end
    end

    local lightSp = CCSprite:createWithSpriteFrameName("zhenshi_build_eff2_"..stIndex..".png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    lightSp:setPosition(self.buildAnimSp:getContentSize().width/2,self.buildAnimSp:getContentSize().height/2)
    self.buildAnimSp:addChild(lightSp,1)

    local lightAnimArr = CCArray:create()
    for kk=stIndex,8 do
        local lightNameStr="zhenshi_build_eff2_"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end
    for kk=1,stIndex-1 do
        local lightNameStr="zhenshi_build_eff2_"..kk..".png"
        local lightFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(lightNameStr)
        if lightFrame then
            lightAnimArr:addObject(lightFrame)
        end
    end

    local lightAnimation=CCAnimation:createWithSpriteFrames(lightAnimArr)
    lightAnimation:setDelayPerUnit(playSpeed)
    local lightAnimate=CCAnimate:create(lightAnimation)
    local lightRepeatForever=CCRepeatForever:create(lightAnimate)
    lightSp:runAction(lightRepeatForever)

    G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
end

function baseBuilding:clickBuilding()
    print("clickBuilding = ",self:getBid(),self:getType(),self:getStatus())
    if self.parent.isMoved==true or self.parent.touchEnable==false then
        do return end
    end

    if newGuidMgr:checkIfForbidClickBuilding(self:getBid()) == true then
        do return end
    end

    -- 合成工厂
    local tCfg=hcgcVoApi:isTaskIngByType_makeTank(self:getBid())
    if tCfg and tCfg.index==hcgcVoApi:getCurTask1Idx() then
        local function callFun()
            -- hcgcVoApi:setTask1(15)
            if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfToNextWhenUnlock then
                newGuidMgr:setHide2()
            end
            if self:getBid()==11 then
                self:showCanBuildAction()
                local function callFun()
                    self:removeBuildRuins()
                    self:getBuildVo():setStatus(1)
                end

                local function callFun2()
                    -- newGuidMgr:setShow()
                    newGuidMgr:checkIfToNextWhenUnlock()
                end
                
                E_dealyFun(self.buildSp, 1, callFun)
                if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfToNextWhenUnlock then
                    E_dealyFun(self.buildSp, 1.5, callFun2)
                end
            elseif self:getBid()==12 then
                self:showCanBuildAction()
                self:getBuildVo():setStatus(0)
            end
        end
        hcgcVoApi:showCleanPanel(3, tCfg, callFun)
        do return end
    elseif tCfg then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_qs_task_pre"),28)
        do return end
    end

    local buildStatus, unlockNeedLv = self:getStatus()
    if buildStatus <= -1 then -- 未开放或未解锁
        chapterTaskVoApi:stopCurStep()
        if littleHelperGuide and littleHelperGuide.isGuiding == true then
            littleHelperGuide:endNewGuid()
        end
        local tipStr = getlocal("backstage180")
        if self.bid==2 then -- 仓库
            tipStr = getlocal("unlockNeedBaseLv",{3})
        elseif self.bid==3 then -- 科研中心
            tipStr = getlocal("unlockNeedBaseLv",{5})
        elseif self.bid==4 then -- 仓库
            tipStr = getlocal("unlockNeedBaseLv",{6})
        elseif self.bid==5 then -- 仓库
            tipStr = getlocal("unlockNeedBaseLv",{11})
        elseif self.bid==6 then -- 装置车间
            tipStr = getlocal("unlockNeedBaseLv",{7})
        elseif self.bid==7 then -- 军团
            tipStr = getlocal("unlockNeedBaseLv",{4})
        elseif self.bid==12 then -- 造船厂
            tipStr = getlocal("unlockNeedBaseLv",{13})
        elseif self.bid==13 then -- 改船厂
            tipStr = getlocal("unlockNeedBaseLv",{13})
        elseif self:getBid()==127 or self:getBid()==128 or self:getBid()==129 then
            do return end
        elseif unlockNeedLv then
            tipStr = getlocal("joinNeedLv", {unlockNeedLv})
        end
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
        do return end
    end

    base:setWait()
    PlayEffect(audioCfg.mouseClick)

    if buildingVoApi:getMovingBuildId() and (self.bid < 16 or self.bid > 45) then
        --移动矿点时退出移动
        mainUI:hideMoveUi()
    end
    
    local delayAction
    if self:getStatus() >= 1 then
        G_isBuildingAnim=true
        if self.rgbv==nil then
            self.rgbv=255
        end
        local fadeOut=CCTintTo:create(0.1,80,80,80)
        local fadeIn=CCTintTo:create(0.1,self.rgbv,self.rgbv,self.rgbv)
        local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
        self.buildSp:runAction(seq)

        local sp = self.buildSp:getChildByTag(8)
        if sp ~= nil then
          local fadeOut=CCTintTo:create(0.1,80,80,80)
          local fadeIn=CCTintTo:create(0.1,self.rgbv,self.rgbv,self.rgbv)
          local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
          sp:runAction(seq)
        end
        local lightIndex = self:getType()==17 and 217 or self:getBid()
        local lightSp = self.parent:getBuildLightSp(lightIndex)
        if lightSp~=nil then
            local fadeOut=CCTintTo:create(0.1,80,80,80)
            local fadeIn=CCTintTo:create(0.1,self.rgbv,self.rgbv,self.rgbv)
            local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
            lightSp=tolua.cast(lightSp,"CCSprite")
            if lightSp then
                deviceHelper:luaPrint("basebuilding lightIndex ..."..tostring(lightIndex))
                lightSp:runAction(seq)
            end
        end

        if self.buildAnimSp~=nil then
            local fadeOut3=CCTintTo:create(0.1,80,80,80)
            local fadeIn3=CCTintTo:create(0.1,self.rgbv,self.rgbv,self.rgbv)
            local seq3=CCSequence:createWithTwoActions(fadeOut3,fadeIn3)
            self.buildAnimSp:runAction(seq3)
        end

        -- 异星武器头顶光球
        if self:getType()==104 then
            local topLightSp = self.buildSp:getChildByTag(87021)
            if topLightSp~=nil then
                local fadeOut=CCTintTo:create(0.1,80,80,80)
                local fadeIn=CCTintTo:create(0.1,self.rgbv,self.rgbv,self.rgbv)
                local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
                topLightSp:runAction(seq)
            end
        end

        -- 机甲建筑上的机甲
        if self:getType()==122 and self.parent and G_isNull(self.parent.sceneSp) == false then
            local mechaSp = self.parent.sceneSp:getChildByTag(5737)
            if mechaSp~=nil then
                local fadeOut=CCTintTo:create(0.1,80,80,80)
                local fadeIn=CCTintTo:create(0.1,self.rgbv,self.rgbv,self.rgbv)
                local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
                mechaSp:runAction(seq)
            end
        end

        delayAction=CCDelayTime:create(0.2)
    else
        delayAction=CCDelayTime:create(0)
    end
    local function clickRealHandler(...)
        G_isBuildingAnim=false
        base:cancleWait()
        --执行具体的事件
        if self.bid<16 or self.bid>100 then --port场景建筑
            -- 没有特殊音效的建筑都使用通用音效，所以不用再判断建筑类型
            if self:getType()==7 then
                G_goto(GT_build, 3, nil, {bid=self.bid})
                newGuidMgr:toNextAfterSelectCommanderCenter()

                if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkClkBuild then
                    newGuidMgr:checkClkBuild()
                end
            elseif self:getType()==8 then
                G_goto(GT_tech, 3)
            elseif self:getType()==10 or self:getType()==5 then  
                local ptb={bid=self.bid}
                G_goto(GT_build, 3, nil, ptb)
            elseif self:getType()==9 then
                local bName=getlocal(buildingCfg[self:getType()].buildName)
                require "luascript/script/game/scene/gamedialog/portbuilding/workshopDialog"
                local td=workshopDialog:new(self.bid)
                local tbArr={getlocal("buildingTab"),getlocal("startProduceProp"),getlocal("chuanwu_scene_process")}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,bName.."("..G_LV()..self:getLevel()..")",true,3)
                sceneGame:addChild(dialog,3)
            elseif self:getType()==6 then
                local function callFun()
                    if hcgcVoApi:isOpen()==true and G_getCache("hcgc_task_guid4")=="true" then
                        local bvo=buildingVoApi:getBuildiingVoByBId(1)
                        -- 主基地小于4级
                        if bvo.level<4 then
                            G_goto(self.bid, 3, 0)
                        else
                            -- 船厂小于4级
                            if self:getLevel()<4 then
                                G_goto(self.bid, 3, 0)
                            else
                                G_goto(self.bid, 3, 1)
                            end
                        end
                    else
                        G_goto(self.bid, 3, newGuidMgr:isNewGuiding() and 1 or nil)
                        newGuidMgr:toNextAfterOpenTankFactory()
                    end
                end
                if hcgcVoApi:isOpen()==true and hcgcVoApi:getCellList()==nil then
                    hcgcVoApi:getData(callFun)
                else
                    callFun()
                end
            elseif self:getType()==14 then
                G_goto(self.bid, 3)
            elseif self:getType()==15 then
                if base.isAllianceSwitch==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_willOpen"),30)
                    do return end
                end 
                if allianceVoApi:isHasAlliance()==false then
                    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
                    local td=allianceDialog:new(1,3)
                    G_AllianceDialogTb[1]=td
                    local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
                    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)
                    sceneGame:addChild(dialog,3)
                else
                    allianceEventVoApi:clear()
                    local td,tbArr
                    if base.allianceNew == 1 then
                      if G_newAllianceUI == 1 then
                            require "luascript/script/game/scene/gamedialog/allianceDialog2021/allianceExistDialog2021"
                            tbArr = {}
                            td=allianceExistDialog2021:new(3)
                        else -- 这版不要了
                            require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceExistDialogNew"
                            tbArr = {}
                            td=allianceExistDialogNew:new(3)
                        end
                    else
                      require "luascript/script/game/scene/gamedialog/allianceDialog/allianceExistDialog"                              
                      tbArr={getlocal("alliance_info_title"),getlocal("alliance_function"),getlocal("alliance_list_scene_list")}
                      td=allianceExistDialog:new(1,3)
                    end
                    
                    G_AllianceDialogTb[1]=td
                    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,3)

                    sceneGame:addChild(dialog,3)
                end
                if littleHelperGuide and littleHelperGuide.isGuiding == true then
                    littleHelperGuide:toNextStep()
                end
            elseif self:getType()==16 then
                   require "luascript/script/game/scene/gamedialog/arenaDialog/arenaTotalDialog"
                   local td=arenaTotalDialog:new()
                   local tbArr={}
                   local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_total"),true,3)
                   sceneGame:addChild(dialog,3)
            elseif self:getType()==17 then
                require "luascript/script/game/scene/scene/WarehouseScene"
                tankWarehouseScene:setShow()
            elseif self:getType()==12 then -- 海军学院
                if base.heroSwitch==0 then
                    do return end
                end
                local function openHeroTotalDialog( ... )
                    require "luascript/script/game/scene/gamedialog/heroDialog/heroTotalDialog"
                    local td=heroTotalDialog:new()
                    local tbArr={}
                    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_12"),true,3)
                    sceneGame:addChild(dialog,3)
                end
                local heroEquipOpenLv=base.heroEquipOpenLv or 30
                if base.he==1 and playerVoApi:getPlayerLevel()>=heroEquipOpenLv then
                  if (heroEquipVoApi and heroEquipVoApi.ifNeedSendRequest==true) or (heroEquipChallengeVoApi and heroEquipChallengeVoApi:getIfNeedSendECRequest()==true) then
                      local function callbackHandler4(fn,data)
                          local ret,sData=base:checkServerData(data)
                          if ret==true then
                              if sData and sData.data.equip then
                                  heroEquipVoApi:formatData(sData.data.equip)
                              end
                              if sData and sData.data and sData.data.hchallenge then
                                  heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                              end
                              openHeroTotalDialog()
                          end
                      end
                      if heroEquipChallengeVoApi:getIfNeedSendECRequest()==true then
                          socketHelper:getHeroEquip(callbackHandler4,1)
                      else
                          socketHelper:getHeroEquip(callbackHandler4)
                      end
                  else
                      openHeroTotalDialog()
                  end
                else
                  openHeroTotalDialog()
                end
            elseif self:getType()==101 then -- 配件车间
                if base.ifAccessoryOpen ==0 then
                    do return end
                end
                local playerLv=playerVoApi:getPlayerLevel()
                if playerLv<8 then
                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("purifying_unlock_player_level",{8}),30)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{8}),30)
                    do return end
                end
                reactorVoApi:showAccessoryMainDialog(3)
            elseif self:getType()==11 then -- 异星研究院
                if base.alien==0 or base.richMineOpen==0 then
                    do return end
                end
                local playerLv=playerVoApi:getPlayerLevel()
                if playerLv<alienTechCfg.openlevel then
                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_unlock_player_level",{alienTechCfg.openlevel}),30)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{alienTechCfg.openlevel}),30)
                    do return end
                end

                require "luascript/script/game/scene/gamedialog/alienTechDialog/alienCenterDialog"
                local td = alienCenterDialog:new()
                local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("sample_build_name_11"),true,3)
                sceneGame:addChild(vd,3)
                    
            elseif self:getType()==102 then -- 远洋中心  里面是服务器外的战场
                if base.oceanCenterSwitch ==0 then
                    do return end
                end
                if base.ladderSwitch==1 then
                    require "luascript/script/config/gameconfig/skyladderCfg"
                    require "luascript/script/game/gamemodel/ladder/ladderVoApi"
                    ladderVoApi:openLadderDialog(3)
                else
                    local permitLevel = 30
                    if serverWarPersonalCfg and serverWarPersonalCfg.buildingOpenLevel then
                        permitLevel = serverWarPersonalCfg.buildingOpenLevel
                    end
                    -- 30级才能进入远
                    if playerVoApi:getPlayerLevel()<permitLevel then
                        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ocean_building_not_permit",{permitLevel}),30)
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{permitLevel}),30)
                        do return end
                    end
                    require "luascript/script/game/scene/gamedialog/oceanCenterDialog"
                    local td=oceanCenterDialog:new()
                    local tbArr={}
                    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_102"),true,3)
                    sceneGame:addChild(dialog,3)
                end
            elseif self:getType()==103 then
                G_goToDialog2New("superEquip",3,nil,1)
            elseif self:getType()==104 then -- 武器研发中心
                alienWeaponVoApi:showDialog()
            elseif self:getType()==105 then -- 海兵军营
                local permitLevel = armorMatrixVoApi:getPermitLevel()
                local bName=getlocal(buildingCfg[self:getType()].buildName)
                if permitLevel and playerVoApi:getPlayerLevel()<permitLevel then
                    -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armorMatrix_building_not_permit",{bName,permitLevel}),30)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{permitLevel}),30)
                    do return end
                end
                local isCan=armorMatrixVoApi:canOpenArmorMatrixDialog(true)
                if isCan==true then
                    local function showCallback()
                        armorMatrixVoApi:showArmorMatrixDialog(4)
                    end
                    armorMatrixVoApi:armorGetData(showCallback)
                end
            elseif self:getType()==18 then
                planeVoApi:showMainDialog(4)
            elseif self:getType()==107 then -- 超时空补给舰
                tenderVoApi:showEnterDialog(4)
            elseif self:getType()==108 then --战争塑像
              warStatueVoApi:showWarStatueDialog(3)
            elseif self:getType()==109 then -- 超时空补给舰
                boatSkinVoApi:showCenterDialog(3)
            elseif self:getType()==110 then -- 战争指挥部
                warDirectorVoApi:showMainDialog(3)
            elseif self:getType()==111 then -- AI部队
                AITroopsFleetVoApi:showDialog(3)
            elseif self:getType()==19 then -- 精锐训练基地
                eliteShipVoApi:showCenterDialog(3)
            elseif self:getType()==113 then -- AI部队
                TDSelectChapterVoApi:showDialog()
            elseif self:getType()==114 then -- 平台战纪念碑
                platWarVoApi:showMemoryMainDialog(3)
            elseif self:getType()==115 then -- 火线补给
                supplyShopVoApi:showMainDialog(3)
            elseif self:getType()==20 then -- 战争飞艇
                warAirShipVoApi:showMainDialog(3)
            elseif self:getType()==117 then -- 军阵
                armyFormationVoApi:showMainDialog(3)
            elseif self:getType()==118 then --卫星情报站
                infoStationVoApi:showMainDialog(3)
            elseif self:getType()==120 then -- 军旅宿舍
                dormitoryVoApi:showMainDialog(3)
            elseif self:getType()==121 then -- 战争传记
                warTaleVoApi:showMainDialog(3)
            elseif self:getType()==122 then -- 灭世机甲
                mechaVoApi:showHelloDialog(3)
            elseif self:getType()==123 then -- 天梯科技
                warTechVoApi:showMainDialog(3)
            elseif self:getType()==124 then -- 战略中心
                strategyCenterVoApi:showMainDialog(3)
            elseif self:getType()==125 then -- 舰队编制
                shipFormationVoApi:showMainDialog(3)
            elseif self:getType()==126 then -- 海参雕像
                poseidonVoApi:showMainDialog(3)
            elseif self:getType()==21 then -- 深海秘宝
                relicVoApi:showMainDialog(3)
            elseif self:getType()==128 then
                dockRefitVoApi:showMainDialog(3)
            elseif self:getType()==129 then -- 战地孤岛
                warLandVoApi:showCityHandler(3)
            end
        else --home场景建筑
            local moveBid = buildingVoApi:getMovingBuildId()
            if moveBid and self.bid >= 16 and self.bid <= 45 then
                if moveBid == self.bid then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceBuilding_moveTip1"),30)
                else
                    local status = self:getStatus()
                    -- print("~~~~~~~~status: ", status)
                    if status == 0 or status == 1 then
                        local function moveCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                buildingVoApi:moveBuild(self.bid)
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceBuilding_moveTip2"),30)
                            else
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceBuilding_moveTip3"),30)
                            end
                        end
                        socketHelper:moveResBuild(moveBid,self.bid,moveCallBack)
                    elseif status == 2 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceBuilding_moveTip4"),30)
                    end
                end
                do return end
            end
            if self:getType()==-1 then --新建建筑
                require "luascript/script/game/scene/gamedialog/resourceBuildDialog"
                local td=resourceBuildDialog:new(self.bid)
                local tbArr={}

                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("resourceBuilding"),true)
                sceneGame:addChild(dialog,3)
                if newGuidMgr:toNextAfterOpenResourceDialog() == true then
                    td:cellClick(1000)
                end

            else --正常的或升级的建筑
                PlayEffect(audioCfg["build_audio_"..self:getType()])
                local ptb={bid=self.bid}
                local td=G_goto(GT_build, 3, nil, ptb)

                table.insert(G_CheckMem,td)
            end
            if littleHelperGuide and littleHelperGuide:isNewGuiding() then
                littleHelperGuide:toNextStep()
            end
        end
    end
    local callFunc=CCCallFunc:create(clickRealHandler)
    local seq3=CCSequence:createWithTwoActions(delayAction,callFunc)
    self.buildSp:runAction(seq3)   
end

function baseBuilding:getHomeCfgPos()
    local _posX,_posY=homeCfg:getBuildingPosById(self:getBid())
    if self.bid>=16 and self.bid<=100 then
        _posX=_posX--+10
        _posY=_posY--+17
    elseif self.bid == 1 then
        local pic = baseSkinVoApi:getUseBuildingPic()
        if pic then
            if pic == "mainBuild_forSkin_1.png" then
                _posX = _posX - 40
                _posY = _posY + 10
            elseif pic == "mainBuild_forSkin_2.png" then
                _posX = _posX - 50
                _posY = _posY + 40
            elseif pic == "mainBuild_forSkin_3.png" then
                _posX = _posX - 50.5
                _posY = _posY + 44
            elseif pic == "mainBuild_forSkin_4.png" then
                _posX = _posX - 55
                _posY = _posY + 45
            elseif pic == "mainBuild_forSkin_5.png" then
                _posX = _posX - 60
                _posY = _posY + 15
            elseif pic == "mainBuild_forSkin_6.png" then
                _posX = _posX - 40
                _posY = _posY + 30
            elseif pic == "mainBuild_forSkin_7.png" then
                _posX = _posX - 25
                _posY = _posY + 35
            elseif pic == "mainBuild_forSkin_8.png" then
                _posX = _posX - 35
                _posY = _posY + 110
            elseif pic == "mainBuild_forSkin_9.png" then
                _posX = _posX - 40
                _posY = _posY + 68
            elseif pic == "mainBuild_forSkin_10.png" then
                _posX = _posX - 40
                _posY = _posY + 70
            elseif pic == "mainBuild_forSkin_11.png" then
                _posX = _posX - 35
                _posY = _posY + 80
            elseif pic == "mainBuild_forSkin_12.png" then
                _posX = _posX - 10
                _posY = _posY + 10
            elseif pic == "mainBuild_forSkin_13.png" then
                _posX = _posX - 55
                _posY = _posY + 85
            elseif pic == "mainBuild_forSkin_18.png" or pic == "mainBuild_forSkin_19.png" then
                _posX = _posX + 35
                _posY = _posY + 35
            elseif pic == "mainBuild_forSkin_20.png" then
                _posX = _posX + 10
                _posY = _posY - 30
            elseif pic == "mainBuild_forSkin_21.png" then
                _posX = _posX - 24
                _posY = _posY + 50
            elseif pic == "mainBuild_forSkin_22.png" then
                _posX = _posX + 10
                _posY = _posY - 30
            elseif pic == "mainBuild_forSkin_23.png" then
                _posX = _posX + 10
                _posY = _posY - 30
            elseif pic == "mainBuild_forSkin_24.png" then
                _posX = _posX + 10
                _posY = _posY - 30
            elseif pic == "mainBuild_forSkin_25.png" then
                _posX = _posX - 30
                _posY = _posY + 70
            elseif pic == "mainBuild_forSkin_26.png" then
                _posX = _posX - 30
                _posY = _posY + 100
            elseif pic == "mainBuild_forSkin_27.png" then
                _posX = _posX - 40
                _posY = _posY + 20
            elseif pic == "mainBuild_forSkin_28.png" then
                _posX = _posX - 50
                _posY = _posY + 120
            elseif pic == "mainBuild_forSkin_29.png" or pic == "mainBuild_forSkin_30.png" then
                _posX = _posX - 65
                _posY = _posY + 75
            elseif pic == "mainBuild_forSkin_31.png" then
                _posX = _posX - 48
                _posY = _posY + 20
            elseif pic == "mainBuild_forSkin_32.png" then
                _posX = _posX - 40
                _posY = _posY + 20
            elseif pic == "mainBuild_forSkin_33.png" then
                _posX = _posX - 48
                _posY = _posY + 20
            elseif pic == "mainBuild_forSkin_34.png" then
                _posX = _posX - 80
                _posY = _posY + 140
            elseif pic == "mainBuild_forSkin_35.png" then
                _posX = _posX - 33
                _posY = _posY + 55
            elseif pic == "mainBuild_forSkin_36.png" then 
                _posX = _posX - 34
                _posY = _posY + 55
            elseif pic == "mainBuild_forSkin_37.png" then -- 基准位置 755 1700
                _posX = _posX - 45
                _posY = _posY + 13
            elseif pic == "mainBuild_forSkin_38.png" then
                _posX = _posX
                _posY = _posY + 80
            elseif pic == "mainBuild_forSkin_39.png" then
                _posX = _posX - 50
                _posY = _posY + 30
            elseif pic == "mainBuild_forSkin_40.png" then
                _posX = _posX - 30
                _posY = _posY - 10
            elseif pic == "mainBuild_forSkin_41.png" then
                _posX = _posX - 110
                _posY = _posY + 80
            elseif pic == "mainBuild_forSkin_42.png" then
                _posX = _posX - 50
                _posY = _posY + 50
            elseif pic == "mainBuild_forSkin_43.png" then
                _posX = _posX - 20
                _posY = _posY + 40
            elseif pic == "mainBuild_forSkin_44.png" or pic == "mainBuild_forSkin_45.png" then
                _posX = _posX - 60
                _posY = _posY + 60
            elseif pic == "mainBuild_forSkin_46.png" then
                _posX = _posX - 20
                _posY = _posY + 50
            elseif pic == "mainBuild_forSkin_47.png" then
                _posX = _posX - 75
                _posY = _posY + 40
            elseif pic == "mainBuild_forSkin_48.png" then
                _posX = _posX - 50
                _posY = _posY + 88
            elseif pic == "mainBuild_forSkin_49.png" then
                _posX = _posX - 110
                _posY = _posY + 35
            elseif pic == "mainBuild_forSkin_50.png" then
                _posX = _posX - 50
                _posY = _posY + 30
            elseif pic == "mainBuild_forSkin_51.png" then
                _posX = _posX - 60
                _posY = _posY + 60
            elseif pic == "mainBuild_forSkin_52.png" then
                _posX = _posX - 10
                _posY = _posY + 75
            elseif pic == "mainBuild_forSkin_53.png"  then
                _posX = _posX - 10
                _posY = _posY + 75
            elseif pic == "mainBuild_forSkin_54.png" then
                _posX = _posX - 0
                _posY = _posY + 35
            elseif pic == "mainBuild_forSkin_55.png" then
                _posX = _posX + 30
                _posY = _posY + 40
            elseif pic == "mainBuild_forSkin_56.png" then
                _posY = _posY + 120
            elseif pic == "mainBuild_forSkin_57.png" then
                _posX = _posX - 20
                _posY = _posY + 50
            elseif pic == "mainBuild_forSkin_58.png" then  --基准位置 755 1700
                _posX = _posX - 58
                _posY = _posY + 29
            elseif pic == "mainBuild_forSkin_59.png" then  --基准位置 755 1700
                _posX = _posX - 10
                _posY = _posY + 70
            elseif pic == "mainBuild_forSkin_60.png" then  --基准位置 755 1700
                _posX = _posX - 35
                _posY = _posY + 40
            elseif pic == "mainBuild_forSkin_61.png" then
                _posX = _posX - 30
                _posY = _posY + 80
            elseif pic == "mainBuild_forSkin_62.png" then
                _posX = _posX - 37
                _posY = _posY + 67
            elseif pic == "mainBuild_forSkin_63.png" then  --基准位置 755 1700
                _posX = _posX+5
                _posY = _posY+120
            elseif pic == "mainBuild_forSkin_64.png" then  --基准位置 755 1700
                _posX = _posX-35
                _posY = _posY+95
            elseif pic == "mainBuild_forSkin_65.png" then  --基准位置 755 1700
                _posX = _posX-35
                _posY = _posY+95
            elseif pic == "mainBuild_forSkin_66.png" then
                _posX = _posX-35
                _posY = _posY+10
            elseif pic == "mainBuild_forSkin_67.png" then  --基准位置 755 1700
                _posX = _posX-55
                _posY = _posY+63
             elseif pic == "mainBuild_forSkin_68.png" then  --基准位置 755 1700
                _posX = _posX-46
                _posY = _posY+43
            elseif pic == "mainBuild_forSkin_69.png" then  --基准位置 755 1700
                _posX = _posX-50
                _posY = _posY-3
            elseif pic == "mainBuild_forSkin_70.png" then  --基准位置 755 1700
                _posX = _posX-45
                _posY = _posY-25
            elseif pic == "mainBuild_forSkin_71.png" then  --基准位置 755 1700
                _posX = _posX-25
                _posY = _posY+50
            elseif pic == "mainBuild_forSkin_72.png" then
                -- _posX = _posX-25
                -- _posY = _posY+50
            elseif pic == "mainBuild_forSkin_73.png" then  --基准位置 755 1700
                _posX = _posX-35
                _posY = _posY+33
            elseif pic == "mainBuild_forSkin_74.png" then  --基准位置 755 1700
                _posX = _posX-35
                _posY = _posY+25
            end
        elseif base.worldCupSwitch == 1 then
            if base.worldCupVersion == 3 then
                _posX=_posX-15
                _posY=_posY+20
            elseif base.worldCupVersion == 4 then
                _posX=_posX-35
                _posY=_posY+30
            end            
        end
    end
    return _posX,_posY
end

function baseBuilding:showBuildAnim()
    local _posX, _posY = self:getHomeCfgPos()
    if self:getStatus() >= 1 then

        local frameName,nameStr,frame,repeatForever
        local animArr=CCArray:create()
        local playSpeed=0.2
        local pointX,pointY

        local stIndex=math.ceil((deviceHelper:getRandom()/100)*9)
        local mainAnimIndex
        if self:getType()==5 then -- 稀土工厂
             if stIndex>6 then
                stIndex=0
             end
             frameName="xitu_"..stIndex..".png"
             for kk=stIndex+1,6 do
                    nameStr="xitu_"..kk..".png"
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    if frame then
                        animArr:addObject(frame)
                    end
             end
             for kk=0,stIndex do
                    nameStr="xitu_"..kk..".png"
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    if frame then
                        animArr:addObject(frame)
                    end
             end
             pointX = -22
             pointY = -17
        elseif self:getType()==4 then -- 油井
            if stIndex>8 then
                stIndex=0
            end
            frameName="oil_"..stIndex..".png"
            for kk=stIndex+1,8 do
                nameStr="oil_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex do
                nameStr="oil_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            pointX = -14
            pointY = -21
        elseif self:getType() == 7 then
            portScene:removeMainBuildAnimBatch()
            local pic = baseSkinVoApi:getUseBuildingPic()
            if pic then
                if pic == "mainBuild_forSkin_1.png" then
                    mainAnimIndex = 1
                    portScene:createMainBuildAnimBatchForSkin(1)
                    G_addMainBuildAnimateForSkin1(self.parent.animBatchNodeForSkin,_posX,_posY,0.8)
                elseif pic == "mainBuild_forSkin_2.png" then
                    mainAnimIndex = 2
                    portScene:createMainBuildAnimBatchForSkin(2)
                    G_addMainBuildAnimateForSkin2(self.parent.animBatchNodeForSkin,_posX,_posY, 0.9)
                elseif pic == "mainBuild_forSkin_3.png" then
                    mainAnimIndex = 3
                    portScene:createMainBuildAnimBatchForSkin(3)
                    G_addMainBuildAnimateForSkin9(self.parent.animBatchNodeForSkin,_posX,_posY, 1.0, true)
                elseif pic == "mainBuild_forSkin_4.png" then
                    mainAnimIndex = 4
                    portScene:createMainBuildAnimBatchForSkin(4)
                    self.parent.animBatchNodeForSkin:setScale(0.85)
                    G_addMainBuildAnimateForSkin12(self.parent.animBatchNodeForSkin,_posX-150,_posY+100)
                elseif pic == "mainBuild_forSkin_5.png" then
                    mainAnimIndex = 5
                    portScene:createMainBuildAnimBatchForSkin(5)
                    G_addMainBuildAnimateForSkin14(self.parent.animBatchNodeForSkin,_posX,_posY,0.8)
                elseif pic == "mainBuild_forSkin_6.png" then
                    mainAnimIndex = 6
                    portScene:createMainBuildAnimBatchForSkin(6)
                    G_addMainBuildAnimateForSkin15(self.parent.animBatchNodeForSkin,_posX-13,_posY-36,0.8)
                elseif pic == "mainBuild_forSkin_7.png" then
                    mainAnimIndex = 7
                    portScene:createMainBuildAnimBatchForSkin(7)
                    G_addMainBuildAnimateForSkin18(self.parent.animBatchNodeForSkin,_posX,_posY,nil,0.85)
                elseif pic == "mainBuild_forSkin_8.png" then
                    mainAnimIndex = 8
                    portScene:createMainBuildAnimBatchForSkin(8)
                    G_addMainBuildAnimateForSkin21(self.parent.animBatchNodeForSkin,_posX,_posY,nil,0.85)
                elseif pic == "mainBuild_forSkin_9.png" then
                    mainAnimIndex = 9
                    portScene:createMainBuildAnimBatchForSkin(9)
                    G_addMainBuildAnimateForSkin23(self.parent.animBatchNodeForSkin,_posX,_posY, 0.9)
                elseif pic == "mainBuild_forSkin_10.png" then
                    mainAnimIndex = 10
                    portScene:createMainBuildAnimBatchForSkin(10)
                    G_addMainBuildAnimateForSkin24(self.parent.animBatchNodeForSkin,_posX,_posY, 0.9, true)
                elseif pic == "mainBuild_forSkin_11.png" then
                    mainAnimIndex = 11
                    portScene:createMainBuildAnimBatchForSkin(11)
                    G_addMainBuildAnimateForSkin25(self.parent.animBatchNodeForSkin,_posX,_posY, 1, true)
                elseif pic == "mainBuild_forSkin_12.png" then
                    mainAnimIndex = 12
                    portScene:createMainBuildAnimBatchForSkin(12)
                    G_addMainBuildAnimateForSkin26(self.parent.animBatchNodeForSkin,_posX-32,_posY+56, 1.6, true)
                elseif pic == "mainBuild_forSkin_13.png" then
                    mainAnimIndex = 13
                    portScene:createMainBuildAnimBatchForSkin(13)
                    G_addMainBuildAnimateForSkin27(self.parent.animBatchNodeForSkin,_posX+10,_posY-30, 0.75, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_14.png" then
                    mainAnimIndex = 14
                    portScene:createMainBuildAnimBatchForSkin(14)
                    G_addMainBuildAnimateForSkin28(self.parent.animBatchNodeForSkin,_posX- 40,_posY+30, 0.7, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_15.png" then
                    mainAnimIndex = 15
                    portScene:createMainBuildAnimBatchForSkin(15)
                    G_addMainBuildAnimateForSkin30(self.parent.animBatchNodeForSkin,_posX-13,_posY-10, 0.8, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_16.png" then
                    mainAnimIndex = 16
                    portScene:createMainBuildAnimBatchForSkin(16)
                    G_addMainBuildAnimateForSkin31(self.parent.animBatchNodeForSkin,_posX,_posY+70, 0.9, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_17.png" then
                    mainAnimIndex = 17
                    portScene:createMainBuildAnimBatchForSkin(17)
                    G_addMainBuildAnimateForSkin32(self.parent.animBatchNodeForSkin,_posX-60,_posY+35, 1, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_18.png" then
                    mainAnimIndex = 18
                    portScene:createMainBuildAnimBatchForSkin(18)
                    G_addMainBuildAnimateForSkin33(self.parent.animBatchNodeForSkin,_posX-60,_posY+35, 1, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_19.png" then
                    mainAnimIndex = 19
                    portScene:createMainBuildAnimBatchForSkin(19)
                    G_addMainBuildAnimateForSkin34(self.parent.animBatchNodeForSkin,_posX-60,_posY+35, 1, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_20.png" then
                    mainAnimIndex = 20
                    portScene:createMainBuildAnimBatchForSkin(20)
                    G_addMainBuildAnimateForSkin35(self.parent.animBatchNodeForSkin,_posX-60,_posY+35, 1, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_21.png" then
                    mainAnimIndex = 21
                    portScene:createMainBuildAnimBatchForSkin(21)
                    G_addMainBuildAnimateForSkin36(self.parent.animBatchNodeForSkin,_posX,_posY, 1, true)
                    self.buildSp:setOpacity(0)
                    -- G_addScale9Sp(self.buildSp,ccp(0,0),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(G_getW(self.buildSp),G_getH(self.buildSp)),{anchorCcp=ccp(0,0),noTouch=true})
                elseif pic == "mainBuild_forSkin_22.png" then
                    mainAnimIndex = 22
                    portScene:createMainBuildAnimBatchForSkin(22)
                    G_addMainBuildAnimateForSkin37(self.parent.animBatchNodeForSkin,_posX-60,_posY+80, 1, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_23.png" then
                    mainAnimIndex = 23
                    portScene:createMainBuildAnimBatchForSkin(23)
                    G_addMainBuildAnimateForSkin38(self.parent.animBatchNodeForSkin,_posX-40,_posY+100, 1, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_24.png" then
                    mainAnimIndex = 24
                    portScene:createMainBuildAnimBatchForSkin(23)
                    G_addMainBuildAnimateForSkin39(self.parent.animBatchNodeForSkin,_posX-60,_posY+80, 1, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_25.png" then
                    mainAnimIndex = 25
                    portScene:createMainBuildAnimBatchForSkin(23)
                    G_addMainBuildAnimateForSkin53(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_26.png" then
                    mainAnimIndex = 26
                    portScene:createMainBuildAnimBatchForSkin(26)
                    G_addMainBuildAnimateForSkin54(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                    -- self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_27.png" then
                    mainAnimIndex = 27
                    portScene:createMainBuildAnimBatchForSkin(27)
                    G_addMainBuildAnimateForSkin55(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_28.png" then
                    mainAnimIndex = 28
                    portScene:createMainBuildAnimBatchForSkin(28)
                    G_addMainBuildAnimateForSkin56(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_29.png" then
                    mainAnimIndex = 29
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin57(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_30.png" then
                    mainAnimIndex = 30
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin58(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_31.png" then
                    mainAnimIndex = 31
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin59(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_32.png" then
                    mainAnimIndex = 32
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin60(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_33.png" then
                    mainAnimIndex = 33
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin61(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_34.png" then
                    mainAnimIndex = 34
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin62(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_35.png" then
                    mainAnimIndex = 35
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin63(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_36.png" then
                    mainAnimIndex = 36
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin64(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_37.png" then
                    mainAnimIndex = 37
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin65(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_38.png" then
                    mainAnimIndex = 38
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin67(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_39.png" then
                    mainAnimIndex = 39
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin66(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_40.png" then
                    mainAnimIndex = 40
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin68(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_41.png" then
                    mainAnimIndex = 41
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin69(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_42.png" then
                    mainAnimIndex = 42
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin70(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_43.png" then
                    mainAnimIndex = 43
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin71(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_44.png" or pic == "mainBuild_forSkin_45.png" then
                    mainAnimIndex = 44
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin72(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_46.png" then
                    mainAnimIndex = 46
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin74(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_47.png" then
                    mainAnimIndex = 47
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin75(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_48.png" then
                    mainAnimIndex = 48
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin76(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_49.png" then
                    mainAnimIndex = 49
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin77(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false, true)
                elseif pic == "mainBuild_forSkin_50.png" then
                    mainAnimIndex = 50
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin78(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_51.png" then
                    mainAnimIndex = 51
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin79(self.parent.animBatchNodeForSkin,_posX,_posY, 1, true)
                    self.buildSp:setOpacity(0)
                elseif pic == "mainBuild_forSkin_52.png" then
                    mainAnimIndex = 52
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin80(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_53.png" or pic == "mainBuild_forSkin_68.png" or pic == "mainBuild_forSkin_69.png" then
                    if pic == "mainBuild_forSkin_53.png" then
                        mainAnimIndex = 53
                        portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                        G_addMainBuildAnimateForSkin81(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                    elseif pic == "mainBuild_forSkin_68.png" then
                        mainAnimIndex = 68
                        portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                        G_addMainBuildAnimateForSkin96(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                    else
                        mainAnimIndex = 69
                        portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                        G_addMainBuildAnimateForSkin97(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                    end
                elseif pic == "mainBuild_forSkin_54.png" then
                    mainAnimIndex = 54
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin82(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_55.png" then
                    mainAnimIndex = 55
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin83(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_56.png" then
                    mainAnimIndex = 56
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin84(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_57.png" then
                    mainAnimIndex = 57
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin85(self.parent.animBatchNodeForSkin,_posX+10,_posY+10, 1, false)
                elseif pic == "mainBuild_forSkin_58.png" then
                    mainAnimIndex = 58
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin86(self.parent.animBatchNodeForSkin,_posX+10,_posY+10, 1, false)
                elseif pic == "mainBuild_forSkin_59.png" then
                    mainAnimIndex = 59
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin87(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_60.png" then
                    mainAnimIndex = 60
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin88(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_61.png" then
                    mainAnimIndex = 61
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin89(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_62.png" then
                    mainAnimIndex = 62
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin90(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_63.png" then
                    mainAnimIndex = 63
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin91(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_64.png" then
                    mainAnimIndex = 64
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin92(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_65.png" then
                    mainAnimIndex = 65
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin93(self.parent.animBatchNodeForSkin,_posX-20,_posY, 1.2, false)
                elseif pic == "mainBuild_forSkin_66.png" then
                    mainAnimIndex = 66
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin94(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_67.png" then
                    mainAnimIndex = 67
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin95(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_70.png" then
                    mainAnimIndex = 70
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin98(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_71.png" then
                    mainAnimIndex = 71
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin99(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_72.png" then
                    mainAnimIndex = 72
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin100(self.parent.animBatchNodeForSkin,_posX-40,_posY+85, 1, false)
                elseif pic == "mainBuild_forSkin_73.png" then
                    mainAnimIndex = 73
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin101(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                elseif pic == "mainBuild_forSkin_74.png" then
                    mainAnimIndex = 74
                    portScene:createMainBuildAnimBatchForSkin(mainAnimIndex)
                    G_addMainBuildAnimateForSkin102(self.parent.animBatchNodeForSkin,_posX,_posY, 1, false)
                end
            elseif base.worldCupSwitch == 1 then
                if base.worldCupVersion == 3 then
                    if stIndex>12 or stIndex < 1  then
                        stIndex=1
                    end
                    frameName="zhanjian_3year"..stIndex..".png"
                    for kk=stIndex+1,12 do
                        nameStr="zhanjian_3year"..kk..".png"
                        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        if frame then
                           animArr:addObject(frame)
                        end
                    end
                    for kk=1,stIndex do
                        nameStr="zhanjian_3year"..kk..".png"
                        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        if frame then
                           animArr:addObject(frame)
                        end
                    end

                    pointX = 15
                    pointY = -104


                    self.balloon1=CCSprite:createWithSpriteFrameName("threeYear_balloon1.png")
                    self.balloon1:setAnchorPoint(ccp(0,0))
                    self.balloon1:setPosition(ccp(_posX-203,_posY))
                    self.balloon1:setVisible(true)
                    --self.buildSp:addChild(balloon1)
                    self.parent.sceneSp:addChild(self.balloon1,self.animOrder)

                    self.balloon2=CCSprite:createWithSpriteFrameName("threeYear_balloon2.png")
                    self.balloon2:setAnchorPoint(ccp(0,0))
                    self.balloon2:setPosition(ccp(_posX+56,_posY+10))
                    --self.buildSp:addChild(balloon2)
                    self.parent.sceneSp:addChild(self.balloon2,self.animOrder)

                    self.threeYearLight=CCSprite:createWithSpriteFrameName("threeYear_light.png")
                    self.threeYearLight:setAnchorPoint(ccp(0,0))
                    self.threeYearLight:setPosition(ccp(_posX-61,_posY+36))
                    local fadeIn = CCFadeTo:create(2,125)
                    local fadeOut = CCFadeTo:create(2,225)
                    local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
                    local repeatForever = CCRepeatForever:create(seq)
                    self.threeYearLight:runAction(repeatForever)
                    self.parent.sceneSp:addChild(self.threeYearLight,self.animOrder)

                    self.threeYearParticle1 = CCParticleSystemQuad:create("public/3yearParticle1.plist")
                    self.threeYearParticle1:setPosition(ccp(_posX-pointX,_posY-pointY))
                    self.threeYearParticle1:setPositionType(kCCPositionTypeGrouped)
                    self.threeYearParticle1:setScale(0.72)
                    self.parent.sceneSp:addChild(self.threeYearParticle1,self.animOrder)

                    self.threeYearParticle2 = CCParticleSystemQuad:create("public/3yearParticle2.plist")
                    self.threeYearParticle2:setPosition(ccp(_posX-pointX,_posY+30))
                    self.threeYearParticle2:setPositionType(kCCPositionTypeGrouped)
                    self.threeYearParticle2:setScale(0.9)
                    self.parent.sceneSp:addChild(self.threeYearParticle2,self.animOrder)

                    self.threeYearParticle3 = CCParticleSystemQuad:create("public/3yearParticle3.plist")
                    self.threeYearParticle3:setPosition(ccp(_posX-pointX,_posY-pointY))
                    --threeYearParticle3:setScale(1.4)
                    self.threeYearParticle3:setPositionType(kCCPositionTypeGrouped)
                    self.parent.sceneSp:addChild(self.threeYearParticle3,self.animOrder)
                elseif base.worldCupVersion == 4 then
                --     self:addMainBuildAnimateFor4year(_posX,_posY)
                -- elseif base.worldCupVersion == 5 then
                    self:addMainBuildAnimateFor5year(_posX,_posY, 0.8)
                end                    
            end
        elseif base.ifAccessoryOpen~=0 and self:getType()==101 then -- 配件车间
             print("配件车间的状态：",self:getStatus())
             if stIndex>19 then
                stIndex=0
             end
             frameName="peijian_"..stIndex..".png"
             for kk=stIndex+1,19 do
                nameStr="peijian_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
             end
             for kk=0,stIndex do
                    nameStr="peijian_"..kk..".png"
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    if frame then
                        animArr:addObject(frame)
                    end
             end
             playSpeed = 0.3
             pointX = 55
             pointY = 20
        elseif self:getType()==1 then -- 铁矿厂
             if stIndex>6 then
                stIndex=0
             end
             frameName="mei_"..stIndex..".png"
             for kk=stIndex+1,6 do
                    nameStr="mei_"..kk..".png"
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    if frame then
                        animArr:addObject(frame)
                    end
             end
             for kk=0,stIndex do
                    nameStr="mei_"..kk..".png"
                    frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    if frame then
                        animArr:addObject(frame)
                    end
             end
             -- playSpeed = 0.3

             pointX = 30
             pointY = -3
        elseif self:getType()==2 then -- 铝矿厂
            if stIndex>4 then
                stIndex=0
            end
            frameName="lu_"..stIndex..".png"
            for kk=stIndex+1,4 do
                nameStr="lu_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex do
                nameStr="lu_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end

            pointX = 13
            pointY = 23
        elseif self:getType()==103 then -- 超级武器
            print("超级武器 action")
            -- if stIndex>5 then
                stIndex=0
            -- end
            frameName="superEquip_build_"..stIndex..".png"
            for kk=stIndex,32 do
                nameStr="superEquip_build_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            -- for kk=0,stIndex do
            --     nameStr="superEquip_build_"..kk..".png"
            --     frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            --     animArr:addObject(frame)
            -- end
            playSpeed=0.3
            pointX = 0
            pointY = 0
        elseif self:getType()==11 then -- 异星科技
            print("异星科技 action")
            -- if stIndex>8 then
                stIndex=0
            -- end
            frameName="alien_tech_build_light_"..stIndex..".png"
            for kk=stIndex,8 do
                nameStr="alien_tech_build_light_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex-1 do
                nameStr="alien_tech_build_light_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.2
            pointX = 7.5
            pointY = -70.5
        elseif self:getType()==104 then -- 异星武器
            print("self:getType()==104 异星武器动画")
            -- 帧0~8
            if stIndex>8 then
                stIndex=0
            end
            frameName="alien_weapon_build_anim_"..stIndex..".png"
            for kk=stIndex,8 do
                nameStr="alien_weapon_build_anim_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex-1 do
                nameStr="alien_weapon_build_anim_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.3
            pointX = 0
            pointY = 0

            -- 异星研发中心大厦头顶光球
            if self:getType()==104 then
                if base.alienWeaponSwitch==1 and playerVoApi:getPlayerLevel()>=alienWeaponCfg.funcOpenLv then
                    local buildTopSP = CCSprite:createWithSpriteFrameName("alien_tech_build_top_light.png")
                    buildTopSP:setAnchorPoint(ccp(0.5,1))
                    buildTopSP:setPosition(ccp(self.buildSp:getContentSize().width/2,self.buildSp:getContentSize().height))
                    buildTopSP:setTag(87021)
                    buildTopSP:setOpacity(0)
                    self.buildSp:addChild(buildTopSP,1)

                    local fadeIn = CCFadeTo:create(2.7,220)
                    local fadeOut = CCFadeTo:create(2.7,0)
                    local seq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
                    local repeatForever = CCRepeatForever:create(seq)
                    buildTopSP:runAction(repeatForever)
                end
            end
        elseif self:getType()==105 then -- 海兵方阵建筑边上的两棵小树
            local treeSp1 = G_addSp(self.buildSp, ccp(128, 20), "armorTree.png", {anchorCcp=ccp(0.5,0), childNum=1})
            local treeSp2 = G_addSp(self.buildSp, ccp(205, 60), "armorTree.png", {anchorCcp=ccp(0.5,0), childNum=1})
        elseif self:getType()==107 then -- 补给舰建筑动画
            if stIndex>6 or stIndex<1 then
                stIndex=1
            end
            frameName="build_anim_"..self:getType().."_"..stIndex..".png"
            for kk=stIndex,6 do
                nameStr="build_anim_"..self:getType().."_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=1,stIndex-1 do
                nameStr="boatRace_anim_"..self:getType().."_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.3
            pointX = -4
            pointY = 7
        elseif self:getType()==109 then -- 大洋牛仔建筑动画
            if stIndex>18 or stIndex<1 then
                stIndex=1
            end
            frameName="boatRace_anim_"..stIndex..".png"
            for kk=stIndex,18 do
                nameStr="boatRace_anim_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=1,stIndex-1 do
                nameStr="boatRace_anim_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.25
            pointX = 6
            pointY = -1
        elseif self:getType()==110 then -- 战争指挥部建筑动画
            if stIndex>18 or stIndex<0 then
                stIndex=1
            end
            frameName="warDirect_actionA_"..stIndex..".png"
            for kk=stIndex,14 do
                nameStr="warDirect_actionA_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex-1 do
                nameStr="warDirect_actionA_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.1
            pointX = 0
            pointY = -95
        elseif self:getType()==111 then -- AI建筑动画
            if stIndex>24 or stIndex<1 then
                stIndex=1
            end
            frameName="ai_build_eff"..stIndex..".png"

            local ixsTb={}
            for i=1,12 do
                table.insert(ixsTb, i)
            end
            for i=12,1,-1 do
                table.insert(ixsTb, i)
            end

            local tb={}
            for kk=stIndex,24 do
                local ixs=ixsTb[kk]
                nameStr="ai_build_eff"..ixs..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=1,stIndex-1 do
                local ixs=ixsTb[kk]
                nameStr="ai_build_eff"..ixs..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end

            playSpeed=0.1
            pointX = -62
            pointY = -20
        elseif self:getType()==113 then
            if stIndex>8 or stIndex<1 then
                stIndex=1
            end
            frameName="towerDefence_build_eff"..stIndex..".png"
            for kk=stIndex,8 do
                nameStr="towerDefence_build_eff"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=1,stIndex-1 do
                nameStr="towerDefence_build_eff"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.1
            pointX = 0
            pointY = 0
        elseif self:getType()==114 then
            if stIndex>8 or stIndex<1 then
                stIndex=1
            end
            frameName="platWar_memoryBuildLight"..stIndex..".png"
            for kk=stIndex,8 do
                nameStr="platWar_memoryBuildLight"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=1,stIndex-1 do
                nameStr="platWar_memoryBuildLight"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.15
            pointX = 8
            pointY = 38
        elseif self:getType()==115 then -- 火线补给
            if stIndex>9 or stIndex<1 then
                stIndex=1
            end
            frameName="supplyShop_build_eff_"..stIndex..".png"
            for kk=stIndex,9 do
                nameStr="supplyShop_build_eff_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex-1 do
                nameStr="supplyShop_build_eff_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.1
            pointX = 0
            pointY = 0
        elseif self:getType()==20 then --战争飞艇
            if self.airShipSp and tolua.cast(self.airShipSp, "CCSprite") then
                self.airShipSp:stopAllActions()
                self.airShipSp:removeFromParentAndCleanup(true)
                self.airShipSp = nil
            end
            local airShipSp = G_showAirShip(warAirShipVoApi:getCurUseShipId())
            airShipSp:setPosition(1990, 1527+160)
            airShipSp:setScale(0.45)
            self.parent.sceneSp:addChild(airShipSp, 2002)
            --飞艇做翻转操作
            G_setSpriteFlip(airShipSp, {x = true, y = false}, false)
            --飞艇做漂浮动作
            local movBy = CCMoveBy:create(1.5, ccp(0, 5))
            airShipSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(movBy, movBy:reverse())))
            
            self.airShipSp = airShipSp
        elseif self:getType()==117 then --阵势
            if stIndex>16 or stIndex<1 then
                stIndex=1
            end
            frameName="zhenshi_build_eff1_"..stIndex..".png"
            for kk=stIndex,9 do
                nameStr="zhenshi_build_eff1_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex-1 do
                nameStr="zhenshi_build_eff1_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.1
            pointX = -14
            pointY = -20
        elseif self:getType()==118 then
            if stIndex>31 or stIndex<1 then
                stIndex=1
            end
            frameName="infostation_eff1_"..stIndex..".png"
            for kk=stIndex,31 do
                nameStr="infostation_eff1_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex-1 do
                nameStr="infostation_eff1_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.1
            pointX = 0
            pointY = 0
        elseif self:getType()==120 then
            if stIndex>20 or stIndex<1 then
                stIndex=1
            end
            frameName="dormitory_lightEff"..stIndex..".png"
            for kk=stIndex,20 do
                nameStr="dormitory_lightEff"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex-1 do
                nameStr="dormitory_lightEff"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.1
            pointX = 0
            pointY = 0
        elseif self:getType()==121 then
            if stIndex>12 or stIndex<1 then
                stIndex=1
            end
            frameName="warTale_buildEff_"..stIndex..".png"
            for kk=stIndex,9 do
                nameStr="warTale_buildEff_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex-1 do
                nameStr="warTale_buildEff_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.1
            pointX = -10
            pointY = -15
        elseif self:getType()==123 then -- 天梯科技
            if stIndex>19 or stIndex<1 then
                stIndex=1
            end
            frameName="warTech_buildEff_"..stIndex..".png"
            for kk=stIndex,19 do
                nameStr="warTech_buildEff_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            for kk=0,stIndex-1 do
                nameStr="warTech_buildEff_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
            end
            playSpeed=0.1
            pointX = 0
            pointY = 0
        elseif self:getType()==124 then -- 战略中心
            frameName="strategyCenter_build_eff_ld_1.png"
            pointX = 0
            pointY = 0
        elseif self:getType()==125 then -- 舰队编制
            frameName="shipformation_eff_g1_1.png"
            pointX = 0
            pointY = 0
        elseif self:getType()==21 then -- 深海秘宝
            frameName="relic_buildAction1.png"
            pointX = 0
            pointY = 0
        elseif self:getType()==128 then
            frameName="building128_1.png"
            pointX = 0
            pointY = 0
        end
        
        if frameName ~= nil then
            self.buildAnimSp=CCSprite:createWithSpriteFrameName(frameName)
            if self.buildAnimSp then
                self.buildAnimSp:setAnchorPoint(ccp(0.5,0.5))
                if self:getType()== 101 then
                    local playerLv=playerVoApi:getPlayerLevel()
                    if playerLv<8 then
                      self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==103 then -- 超级装备
                    if base.superEquipSwitch~=1 or G_getBHVersion()==2 then
                        self.buildAnimSp:setVisible(false)
                    end
                    if playerVoApi:getPlayerLevel()<superEquipVoApi:getPermitLevel() then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==11 then -- 异性研究院
                    if base.alien~=1 or playerVoApi:getPlayerLevel()<alienTechCfg.openlevel then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==104 then -- 异性研究院
                    if base.alienWeaponSwitch~=1 or playerVoApi:getPlayerLevel()<alienWeaponCfg.funcOpenLv then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==107 then -- 超时空补给舰
                    if base.tenderSwitch~=1 or playerVoApi:getPlayerLevel()<tenderVoApi:getPermitLevel() then
                        self.buildAnimSp:setVisible(false)
                    end
                    self.buildAnimSp:setAnchorPoint(ccp(0.5,1))
                elseif self:getType()==109 then -- 超时空补给舰
                    if base.boatSkinSwitch~=1 or playerVoApi:getPlayerLevel()<boatSkinVoApi:getOpenLevel() then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==110 then
                    if base.warDirectorSwitch~=1 or playerVoApi:getPlayerLevel()<warDirectorVoApi:getOpenLevel() then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==111 then
                    if AITroopsFleetVoApi:isOpen()~=1 then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==113 then
                    if TDSelectChapterVoApi:isOpen()==false then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==114 then
                    if base.platWarMemorySwitch ~= 1 then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==117 then
                    if G_checkSwitchOpen("armyFormationSwitch") ~= true then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==118 then
                    if infoStationVoApi:isOpen()==false then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==120 then
                    if dormitoryVoApi:isOpen()==false then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==121 then
                    if warTaleVoApi:checkSwitchOpen()==false then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==122 then
                    if mechaVoApi:checkOpen()==false then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==123 then
                    if warTechVoApi:checkSwitchOpen()==false or playerVoApi:getPlayerLevel() < warTechVoApi:getShowBuildLevel() then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==124 then
                    if strategyCenterVoApi:checkSwitchOpen()==false or playerVoApi:getPlayerLevel() < strategyCenterVoApi:getShowBuildLevel() then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==125 then     --舰队编制
                    if shipFormationVoApi:checkSwitchOpen()==false or playerVoApi:getPlayerLevel() < shipFormationVoApi:getShowBuildLevel() then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==21 then     --深海秘宝
                    if relicVoApi:checkOpen() == false then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getType()==128 then 
                    if dockRefitVoApi:checkSwitch() == false then
                        self.buildAnimSp:setVisible(false)
                    end
                elseif self:getStatus()==0 then --解锁了还没有建造不能播放生产动画
                     self.buildAnimSp:setVisible(false)
                end
                if self.parent~=nil then
                    if self:getType()==114 and self.parent.sceneSp then -- spriteBatchNode不支持图片叠加模式，需要发光的动画序列帧不能用batchNode加载
                        G_setBlendFunc(self.buildAnimSp,GL_ONE,GL_ONE)
                        self.parent.sceneSp:addChild(self.buildAnimSp, 2001)
                    elseif self.parent.sceneSp and (self:getType()==118) then
                        self.parent.sceneSp:addChild(self.buildAnimSp, self.grayBuildOrder + 1)
                    elseif self:getType()==117 and self.parent.sceneSp then
                        self.buildAnimSp:setScale(0.9)
                        self.parent.sceneSp:addChild(self.buildAnimSp, self.grayBuildOrder + 1)
                    elseif self:getType()==123 and self.parent.sceneSp then
                        G_setBlendFunc(self.buildAnimSp,GL_ONE,GL_ONE)
                        self.parent.sceneSp:addChild(self.buildAnimSp, self.grayBuildOrder + 1)
                    elseif mainAnimIndex and mainAnimIndex > 0 and self.parent.animBatchNodeForSkin then
                        self.parent.sceneSp:addChild(self.buildAnimSp)
                    elseif self.parent.animBatchNode2 ~= nil and (self:getBid()==120 or self:getType()==121 or self:getType()==123 or self:getType()==124 ) then
                        if self:getType() == 121 then
                            self.buildAnimSp:setScale(1.36)
                        end
                        self.parent.animBatchNode2:addChild(self.buildAnimSp)
                    elseif self.parent.animBatchNode3 ~= nil and (self:getType()==125 or self:getType()==21 or self:getType()==128) then
                        self.parent.animBatchNode3:addChild(self.buildAnimSp)
                    elseif self.parent.animBatchNode~=nil then
                        self.parent.animBatchNode:addChild(self.buildAnimSp)
                    end
                end
                if pointX ~= nil and pointY ~= nil then
                    self.buildAnimSp:setPosition(_posX-pointX,_posY-pointY)
                end
                local delayTime = 0
                if self:getType()==103 then
                    delayTime = 2
                end
                local animation=CCAnimation:createWithSpriteFrames(animArr)
                animation:setDelayPerUnit(playSpeed)
                local animate=CCAnimate:create(animation)
                local delay = CCDelayTime:create(delayTime)
                local seq = CCSequence:createWithTwoActions(animate,delay)
                repeatForever=CCRepeatForever:create(seq)
                self.buildAnimSp:runAction(repeatForever)

                if self:getBid()==110 then
                    self:addWarDirectorBuildAnim(stIndex,playSpeed)
                elseif self:getBid()==111 then
                    self:addAiAnim(stIndex,playSpeed)
                elseif self:getBid()==114 then
                    self:addPlatWarBuildAnim(stIndex,playSpeed)
                elseif self:getBid()==115 then
                    self:addSupplyShopBuildAnim(stIndex,0.04)
                elseif self:getBid()==117 then
                    self:addZhenshiBuildAnim(stIndex, playSpeed)
                elseif self:getBid()==118 then
                    self:addInfoStationAnim(stIndex, 0.1)
                elseif self:getBid()==120 then
                    self:addDormitoryAnim(stIndex, 0.1)
                elseif self:getBid()==123 then
                    self:addWarTechAnim(0.2)
                elseif self:getBid()==124 then      --战略中心建筑动画
                    self.buildAnimSp:setOpacity(0)
                    self:addStrategyCenterAnim()
                elseif self:getBid()==125 then       --舰队编制建筑动画
                    self:addShipFormationAnim()
                elseif self:getBid()==127 then       --深海秘宝建筑动画
                    self:addRelicAnim()
                elseif self:getBid()==128 then
                    self:addBuildEff128()
                end
            end
        end
    end
end

function baseBuilding:addBuildEff128()
    if self.buildAnimSp==nil then
        do return end
    end
    local action = G_getImageSequenceAnimate("building128_",1,10,0.1,true)
    self.buildAnimSp:runAction(action)
    self.buildAnimSp:setScale(1.3)
end

function baseBuilding:getTopHeadPos()
    local tipX, tipY, headX, headY = 0, 0, 0, 0
    if self:getType()==1 then --铁矿
        tipX = -18
        tipY = -10
        headX = -15
        headY = 0
    elseif self:getType()==5 then --水晶工厂等级图标
        tipX = -10
        tipY = -5
        headX = -14
        headY = 7
    elseif self:getType()==6 then --造船厂
        tipX = -10
        tipY = 20
        headX = -15
        headY = 32
    elseif self:getType()==14 then --改装车间
        tipX = -25
        tipY = 10
        headX = -27
        headY = 21
    elseif self:getType()==8 then --科研中心
        tipX = -40
        tipY = -10
        headX = -40
        headY = 2
    elseif self:getType()==7 then --主基地
        tipX = -50
        tipY = -5
        headX = -50
        headY = 0
    elseif self:getType()==9 then --道具厂
        tipX = -18
        tipY = -10
        headX = -21
        headY = 1
    elseif self:getType()==2 then --铝矿
        tipX = -25
        tipY = -5
        headX = -30
        headY = 0
    elseif self:getType()==15 then --军团
        tipX = -30
        tipY = 0
        headX = -40
        headY = 50
    elseif self:getType()==16 then --作战中心
        tipX = -30
        tipY = -10
        headX = -20
        headY = 75
    elseif self:getType()==10 then --仓库
        tipX = -15
        tipY = -15
        headX = -17
        headY = -3
    elseif self:getType()==12 then --军事学院
        tipX = -35
        tipY = -5
        headX = -43
        headY = 66
    elseif self:getType()==101 then --配件厂
        tipX = -15
        tipY = 0
        headX = -15
        headY = 55
    elseif self:getType()==3 then --钛矿
        tipX = -25
        tipY = -10
        headX = -25
        headY = 0
    elseif self:getType()==4 then --石油
        tipX = -15
        tipY = -15
        headX = -15
        headY = 0
    elseif self:getType()==102 then --远洋中心
        tipX = -36
        tipY = -20
        headX = -45
        headY = 45
    elseif self:getType()==103 then --远洋中心
        tipX = 15
        tipY = -40
    elseif self:getType()==11 then -- 异星科技
        tipX = -50
        tipY = -15
        headX = -65
        headY = 55
    elseif self:getType()==104 then -- 异星武器
        tipX = 0
        tipY = 0
        headX = -2
        headY = 75
    elseif self:getType()==105 then -- 装甲矩阵
        tipX = 0
        tipY = 0
        headX = -5
        headY = 50
    elseif self:getType()==109 then
        tipX = 0
        tipY = 0
        headX = 0
        headY = 95
    elseif self:getType()==107 then -- 装甲矩阵
        tipX = -80
        tipY = -40
        headX = -40
        headY = 10
    elseif self:getType()==110 then 
        tipX = 0
        tipY = 0
        headX = -7
        headY = 130
    elseif self:getType()==111 then 
        tipX = 0
        tipY = 0
        headX = -50
        headY = 86
    elseif self:getType()==113 then 
        tipX = 0
        tipY = -30
        headX = -10
        headY = 86
    elseif self:getType()==19 then 
        tipX = -15
        tipY = -35
        headX = -13
        headY = 0
    elseif self:getType()==114 then 
        tipX = -22
        tipY = -25
        headX = 0
        headY = 0
    elseif self:getType()==115 then
        tipX = -15
        tipY = -20
        headX = -60
        headY = 90
    elseif self:getType()==117 then
        tipX = -15
        tipY = -15
        headX = -65
        headY = 55
    elseif self:getType()==118 then 
        tipX = 0
        tipY = 0
        headX = -15
        headY = 60
    elseif self:getType()==120 then 
        tipX = 0
        tipY = 0
        headX = -55
        headY = 100
    elseif self:getType()==121 then 
        tipX = 0
        tipY = 0
        headX = -15
        headY = 60
    elseif self:getType()==122 then
        tipX = -20
        tipY = -10
        headX = -20
        headY = 90
    elseif self:getType()==125 then
        tipX = 0
        tipY = 0
        headX = 8
        headY = 125
    else
        tipX = -20
        tipY = -10
        headX = -20
        headY = 60
    end
    return tipX, tipY, headX, headY
end

function baseBuilding:changeImageHandler(changeImage)
    if changeImage then
        if self.buildSp~=nil then
            self.buildSp:removeFromParentAndCleanup(true)
            self.buildSp=nil
            if self.lvLb~=nil then
                self.lvLb:removeFromParentAndCleanup(true)
                self.lvLb = nil
            end
            if self.ccprogress~=nil then
                self.ccprogress:removeFromParentAndCleanup(true)
                self.ccprogress = nil
            end
            if self.lvTip~=nil then
                self.lvTip:removeFromParentAndCleanup(true)
                self.lvTip = nil
            end
            if self.buildAnimSp~=nil then
                self.buildAnimSp:removeFromParentAndCleanup(true)
                self.buildAnimSp = nil
            end

            if self.specialIcon~=nil then
                self.specialIcon:removeFromParentAndCleanup(true)
                self.specialIcon = nil
            end
            if self.balloon1~=nil then
                self.balloon1:removeFromParentAndCleanup(true)
                self.balloon1 = nil
            end
            if self.balloon2~=nil then
                self.balloon2:removeFromParentAndCleanup(true)
                self.balloon2 = nil
            end
            if self.threeYearLight~=nil then
                self.threeYearLight:removeFromParentAndCleanup(true)
                self.threeYearLight = nil
            end
            if self.threeYearParticle1~=nil then
                self.threeYearParticle1:removeFromParentAndCleanup(true)
                self.threeYearParticle1 = nil
            end
            if self.threeYearParticle2~=nil then
                self.threeYearParticle2:removeFromParentAndCleanup(true)
                self.threeYearParticle2 = nil
            end
            if self.threeYearParticle3~=nil then
                self.threeYearParticle3:removeFromParentAndCleanup(true)
                self.threeYearParticle3 = nil
            end

            if self.spTb_4year then
                for k,v in pairs(self.spTb_4year) do
                    if v then
                        v:stopAllActions()
                        v:removeFromParentAndCleanup(true)
                    end
                end
                self.spTb_4year = nil
            end

            if self.spTb_5year then
                for k,v in pairs(self.spTb_5year) do
                    if v then
                        v:stopAllActions()
                        v:removeFromParentAndCleanup(true)
                    end
                end
                self.spTb_5year = nil
            end

            self:removeMoveBoxForResBuilding()
        end
    end
end

-- 建筑未解锁时，显示废墟
function baseBuilding:showBuildRuins()

    if self:getBid() == 127 or self:getBid() == 128 or self:getBid() == 129 then
        do return end
    end

    if self.buildRuinsSp ~= nil then
        do return end
    end

    -- print("showBuildRuins",self:getBid())
    self.buildRuinsSp, self.buildWallSp1, self.buildWallSp2 = homeCfg:getRuinsSp(self:getBid(), self.parent.buildBatchNode, self.grayBuildOrder)
    if self.buildRuinsSp then
        local pos = homeCfg:getRuinsPosById(self:getBid())
        if self.parent.sceneSp then
            -- 废墟冒火特效，塔吊动画
            self.ruinsEffectSp, self.towerActionSp = homeCfg:getRuinsEffectSp(self:getBid(), self.parent.animBatchNode, self.grayBuildOrder + 1, true)
        end
    end
end

function baseBuilding:showCanBuildAction()

    self:setLastStatus(self:getStatus())    

    self.rgbv=255
    
    if self.buildWallSp1 then
        self.buildWallSp1:setVisible(true)
    end

    if self.buildWallSp2 then
        self.buildWallSp2:setVisible(true)
    end

    if self.towerActionSp then
        self.towerActionSp:setVisible(true)
    end

    if self.ruinsEffectSp then
        self.ruinsEffectSp:setVisible(false)
    end

    self:getBuildVo():setLastStatus(0)
end

function baseBuilding:removeBuildRuins()

    self:setLastStatus(self:getStatus())

    if self.buildRuinsSp then
        self.buildRuinsSp:removeFromParentAndCleanup(true)
        self.buildRuinsSp = nil
    end

    if self.buildWallSp1 then
        self.buildWallSp1:removeFromParentAndCleanup(true)
        self.buildWallSp1 = nil
    end

    if self.buildWallSp2 then
        self.buildWallSp2:removeFromParentAndCleanup(true)
        self.buildWallSp2 = nil
    end

    if self.ruinsEffectSp then
        self.ruinsEffectSp:removeFromParentAndCleanup(true)
        self.ruinsEffectSp = nil
    end

    if self.towerActionSp then
        self.towerActionSp:removeFromParentAndCleanup(true)
        self.towerActionSp = nil
    end

    if self.buildSp then
        self.buildSp:setVisible(true)
    end

    if self.buildAnimSp then
        self.buildAnimSp:setVisible(true)
    end
end

function baseBuilding:refreshBuildTopIcon()
    local _posX,_posY=homeCfg:getBuildingPosById(self:getBid())
    -- 建筑上方的正在进行项目图标
    if self:getType()==8 then  --科研中心
        if SizeOfTable(technologySlotVoApi.allSlots)>0 then
            local ptechVo=technologySlotVoApi:getCurProduceSlot()
            if self.produceTipSp==nil then
                self.produceTipSp=CCSprite:createWithSpriteFrameName("ProductTankDialog.png")
                self.curProduceTipTid=ptechVo.id
                local tcfg=techCfg[tonumber(ptechVo.id)]
                self.curProduceTipSp=CCSprite:createWithSpriteFrameName(tcfg.icon)
                self.curProduceTipSp:setAnchorPoint(ccp(0.5,0.5))
                self.curProduceTipSp:setScale(0.5)
                self.curProduceTipSp:setPosition(ccp(self.produceTipSp:getContentSize().width/2,self.produceTipSp:getContentSize().height/2+5))
                self.produceTipSp:addChild(self.curProduceTipSp)
                local tagPointSub=buildingCfg[self:getType()].tagPos
                local addx,addy = 0,22
                addx = -40
                addy = 110
                self.produceTipSp:setPosition(ccp(_posX+addx,_posY+addy))
                self.parent.sceneSp:addChild(self.produceTipSp,self.nameLbOrder)
            end
            if self.curProduceTipTid~=ptechVo.id then
                self.curProduceTipTid=ptechVo.id
                if self.curProduceTipSp~=nil then
                    self.curProduceTipSp:removeFromParentAndCleanup(true)
                    local tcfg=techCfg[tonumber(ptechVo.id)]    
                    self.curProduceTipSp=CCSprite:createWithSpriteFrameName(tcfg.icon)
                    self.curProduceTipSp:setAnchorPoint(ccp(0.5,0.5))
                    local scale = 50/self.curProduceTipSp:getContentSize().width
                    self.curProduceTipSp:setScale(scale)
                    self.curProduceTipSp:setPosition(ccp(self.produceTipSp:getContentSize().width/2,self.produceTipSp:getContentSize().height/2+8))
                    self.produceTipSp:addChild(self.curProduceTipSp)
                end
            end
        else
            if self.produceTipSp~=nil then
                self.produceTipSp:removeFromParentAndCleanup(true)
                self.produceTipSp=nil
            end
        end
    elseif self:getType()==6 then  --坦克生产工厂
        if SizeOfTable(tankSlotVoApi:getSoltByBid(self.bid))>0 then
            local slotVo=tankSlotVoApi:getCurProduceSlot(self.bid)
            if self.produceTipSp==nil then
                self.produceTipSp=CCSprite:createWithSpriteFrameName("ProductTankDialog.png")
                
                self.curProduceTipTid=slotVo.itemId
                local tcfg=tankCfg[tonumber(slotVo.itemId)]
                self.curProduceTipSp=CCSprite:createWithSpriteFrameName(tcfg.icon)
                self.curProduceTipSp:setAnchorPoint(ccp(0.5,0.5))
                local scale = 50/self.curProduceTipSp:getContentSize().width
                self.curProduceTipSp:setScale(scale)
                self.curProduceTipSp:setPosition(ccp(self.produceTipSp:getContentSize().width/2,self.produceTipSp:getContentSize().height/2+5))
                self.produceTipSp:addChild(self.curProduceTipSp)
                local tagPointSub=buildingCfg[self:getType()].tagPos
                local addX = 0
                local addY = -5
                addX = 0
                addY = 150
                self.produceTipSp:setPosition(ccp(_posX+addX,_posY+addY))
                self.parent.sceneSp:addChild(self.produceTipSp,self.nameLbOrder)
            end
            if self.curProduceTipTid~=slotVo.itemId then
                self.curProduceTipTid=slotVo.itemId
                if self.curProduceTipSp~=nil then
                    self.curProduceTipSp:removeFromParentAndCleanup(true)
                    local tcfg=tankCfg[tonumber(slotVo.itemId)]   
                    self.curProduceTipSp=CCSprite:createWithSpriteFrameName(tcfg.icon)
                    self.curProduceTipSp:setAnchorPoint(ccp(0.5,0.5))
                    local scale = 50/self.curProduceTipSp:getContentSize().width
                    self.curProduceTipSp:setScale(scale)
                    self.curProduceTipSp:setPosition(ccp(self.produceTipSp:getContentSize().width/2,self.produceTipSp:getContentSize().height/2+5))
                    self.produceTipSp:addChild(self.curProduceTipSp)
                end
            end
        else
            if self.produceTipSp~=nil then
                self.produceTipSp:removeFromParentAndCleanup(true)
                self.produceTipSp=nil
            end
        end
    elseif self:getType()==14 then  --坦克改装工厂
        if SizeOfTable(tankUpgradeSlotVoApi:getSoltByBid(self.bid))>0 then
            local slotVo=tankUpgradeSlotVoApi:getCurProduceSlot(self.bid)
            if self.produceTipSp==nil then
                self.produceTipSp=CCSprite:createWithSpriteFrameName("ProductTankDialog.png")
                self.curProduceTipTid=slotVo.itemId
                local tcfg=tankCfg[tonumber(slotVo.itemId)]
                self.curProduceTipSp=CCSprite:createWithSpriteFrameName(tcfg.icon)
                self.curProduceTipSp:setAnchorPoint(ccp(0.5,0.5))
                local scale = 50/self.curProduceTipSp:getContentSize().width
                self.curProduceTipSp:setScale(scale)
                self.curProduceTipSp:setPosition(ccp(self.produceTipSp:getContentSize().width/2,self.produceTipSp:getContentSize().height/2+5))
                self.produceTipSp:addChild(self.curProduceTipSp)
                local tagPointSub=buildingCfg[self:getType()].tagPos
                local addX,addY = -10,-18
                addX = -20
                addY = 135
                self.produceTipSp:setPosition(ccp(_posX+addX,_posY+addY))
                self.parent.sceneSp:addChild(self.produceTipSp,self.nameLbOrder)
            end
            if self.curProduceTipTid~=slotVo.itemId then
                self.curProduceTipTid=slotVo.itemId
                if self.curProduceTipSp~=nil then
                    self.curProduceTipSp:removeFromParentAndCleanup(true)
                    local tcfg=tankCfg[tonumber(slotVo.itemId)]   
                    self.curProduceTipSp=CCSprite:createWithSpriteFrameName(tcfg.icon)
                    self.curProduceTipSp:setAnchorPoint(ccp(0.5,0.5))
                    local scale = 50/self.curProduceTipSp:getContentSize().width
                    self.curProduceTipSp:setScale(scale)
                    self.curProduceTipSp:setPosition(ccp(self.produceTipSp:getContentSize().width/2,self.produceTipSp:getContentSize().height/2+5))
                    self.produceTipSp:addChild(self.curProduceTipSp)
                end
            end
        else
            if self.produceTipSp~=nil then
                self.produceTipSp:removeFromParentAndCleanup(true)
                self.produceTipSp=nil
            end
        end
    elseif self:getType()==9 then  --道具制造车间
        if SizeOfTable(workShopSlotVoApi.allSlots)>0 then
            local slotVo=workShopSlotVoApi:getProductSolt()
            if self.produceTipSp==nil then
                self.produceTipSp=CCSprite:createWithSpriteFrameName("ProductTankDialog.png")
                self.curProduceTipTid=slotVo.itemId
                local pid="p"..slotVo.itemId
                local tcfg=propCfg[pid]
                self.curProduceTipSp=CCSprite:createWithSpriteFrameName(tcfg.icon)
                self.curProduceTipSp:setAnchorPoint(ccp(0.5,0.5))
                self.curProduceTipSp:setScale(0.6)
                self.curProduceTipSp:setPosition(ccp(self.produceTipSp:getContentSize().width/2,self.produceTipSp:getContentSize().height/2+5))
                self.produceTipSp:addChild(self.curProduceTipSp)
                local tagPointSub=buildingCfg[self:getType()].tagPos
                local addX,addY = 0,10
                addX = -10
                addY = 95
                self.produceTipSp:setPosition(ccp(_posX+tagPointSub.x-5,_posY+addY))
                self.parent.sceneSp:addChild(self.produceTipSp,self.nameLbOrder)
            end
            if self.curProduceTipTid~=slotVo.itemId then
                self.curProduceTipTid=slotVo.itemId
                if self.curProduceTipSp~=nil then
                    self.curProduceTipSp:removeFromParentAndCleanup(true)
                    local pid="p"..slotVo.itemId
                    local tcfg=propCfg[pid]   
                    self.curProduceTipSp=CCSprite:createWithSpriteFrameName(tcfg.icon)
                    self.curProduceTipSp:setAnchorPoint(ccp(0.5,0.5))
                    self.curProduceTipSp:setScale(0.4)
                    self.curProduceTipSp:setPosition(ccp(self.produceTipSp:getContentSize().width/2,self.produceTipSp:getContentSize().height/2+5))
                    self.produceTipSp:addChild(self.curProduceTipSp)
                end
            end
        else
            if self.produceTipSp~=nil then
                self.produceTipSp:removeFromParentAndCleanup(true)
                self.produceTipSp=nil
            end
        end
    end
end

function baseBuilding:refreshLevelUpProgressBar()
    local _posX,_posY=homeCfg:getBuildingPosById(self:getBid())
    if self.ccprogress==nil and self:getStatus()==2 then --添加升级进度条
        --node:父容器 point:坐标 tagPro:proGress tag值  tagLabel: label tag值 labelText:显示的文字 spriteNameBg:背景图帧名 spriteNamePro:前景图帧名
        if self:getType()==-1 then
            do return end
        end 
        self.lastLevel = self:getLevel()
        local tagPointSub=buildingCfg[self:getType()].tagPos
        local xsub=0
        local ysub=0
        if self:getType()<5 then
            ysub=ysub+40
        elseif self:getType()==5 then
            ysub=ysub-10
        end
        local progressScaleX=1
        if self.bid>=16 then
            progressScaleX=0.7
        end
        -- 调整建筑升级进度条的位置
        if self:getType()==1 then -- 铁矿
            xsub = -10
            ysub = -10
        elseif self:getType()==2 then -- 铝厂
            xsub = -22
            ysub = -10
        elseif self:getType()==3 then -- 钛厂
            xsub = -17
            ysub = -15
        elseif self:getType()==4 then -- 石油
            xsub = -5
            ysub = -28
        elseif self:getType()==5 then -- 水晶工厂
            xsub = -20
            ysub = -30
        elseif self:getType()==6 then -- 造船厂
            xsub = -10
            ysub = -33
        elseif self:getType()==7 then -- 主基地
            xsub = -50
            ysub = -100
        elseif self:getType()==8 then -- 科研中心
            xsub = -50
            ysub = -55
        elseif self:getType()==10 then -- 仓库
            xsub = -15
            ysub = -40
        elseif self:getType()==14 then -- 改装车间
            xsub = -30
            ysub = -40
        elseif self:getType()==9 then -- 装置车间
            xsub = -8
            ysub = -34
        elseif self:getType()==18 then -- 大飞机
            xsub = -5
            ysub = -40
            progressScaleX = 1.3
        elseif self:getType()==19 then -- 精锐训练场
            xsub = -15
            ysub = -100
            progressScaleX = 1.7
        end
        
        if self:getType()==18 or self:getType()==19 then
            progressScaleX = 1.7
        end
        AddProgramTimer(self.parent.sceneSp,ccp(_posX+tagPointSub.x+xsub,_posY+ysub),(self:getBid()*100)+10,nil,nil,"BuildUpBarBg.png","BuildUpBar.png",(self:getBid()*100)+11,progressScaleX,nil,nil,nil,self.progressOrder)
        self.ccprogress=self.parent.sceneSp:getChildByTag((self:getBid()*100)+10)
        self.ccprogress=tolua.cast(self.ccprogress,"CCProgressTimer")
        self.ccprogress:setPercentage(self:getPercent()*100)
    elseif self:getStatus()==2 then --刷新升级进度条
        self.ccprogress=tolua.cast(self.ccprogress,"CCProgressTimer")
        self.ccprogress:setPercentage(self:getPercent()*100)
    elseif self:getStatus()==1 then --升级完成
        if self.ccprogress~=nil then
            self.ccprogress:removeFromParentAndCleanup(true)
            self.ccprogress=nil
            tolua.cast(self.parent.sceneSp:getChildByTag((self:getBid()*100)+11),"CCSprite"):removeFromParentAndCleanup(true)
            if self.lastLevel and self.lastLevel < self:getLevel() then
                buildingVoApi:addBuildLevelUpEff(self.buildSp, self:getBid(), self.parent.sceneSp, 1999, 3003)
                do return false end
            end
        end
    elseif self:getStatus()==0 then --取消建造
        if self.ccprogress~=nil then
            self.ccprogress:removeFromParentAndCleanup(true)
            self.ccprogress=nil
            tolua.cast(self.parent.sceneSp:getChildByTag((self:getBid()*100)+11),"CCSprite"):removeFromParentAndCleanup(true)
            self:showCanBuildAction()
        end
    end
end

function baseBuilding:refreshNameAndLevelLabel()
    local blevel=self:getLevel()
    if self.lvLb~=nil then
        
        if blevel>0 then
            self.lvLb:setString(self:getNameAndLevel(blevel))
        else
            self.lvLb:setString(self:getNameAndLevel(""))
        end
        if self:getType()==15 and self:getLevel()==0 and allianceVoApi:getSelfAlliance() then
            if allianceVoApi:getSelfAlliance().level~=nil then
                self.lvLb:setString(self:getNameAndLevel(allianceVoApi:getAllianceLevel()))
            end
        end
        -- 名字和等级的背景蓝条随文字长短变化
        local lvTipScaleX = (self.lvLb:getContentSize().width+50) / self.lvTip:getContentSize().width
        if self:getStatus() < 1 then
            self.lvLb:setString("")
            lvTipScaleX=0
        end
        self.lvTip:setScaleX(lvTipScaleX)
    end
end

-- 新手引导期间，内矿显示需要动画
function baseBuilding:checkShowNeedAction()
    if self:getBuildType() == 1 and newGuidMgr:isNewGuiding() and portScene:checkNewGuid3EnemyValid() then -- 内矿显示需要动画

        self.buildSp:setOpacity(0)

        G_addOneEff(self.parent.sceneSp, ccp(self.buildSp:getPositionX(), self.buildSp:getPositionY()), 14, "guide3_fadeIn", {delay=0.1, isOne = true, childNum = 2003, blendInfo = {GL_SRC_ALPHA, GL_ONE}})
        
        local fadeIn1 = CCFadeIn:create(0.75)
        local fadeIn2 = CCFadeIn:create(0.75)
        self.buildSp:runAction(fadeIn1)
    end
end

function baseBuilding:refreshMechaShow()
    if self:getStatus() ~= 1 then
        do return end
    end
    if self:getBid() ~= 122 then
        do return end
    end
    local parentSp = nil
    if self.parent and G_isNull(self.parent.sceneSp) == false then
        parentSp = self.parent.sceneSp
    end
    if parentSp == nil then
        do return end
    end
    local mechaId = mechaVoApi:getBuildShowMechaId()
    if mechaId == nil then
        self.curShowMechaId = nil
        for i = 5737, 5739, 1 do
            local sp = tolua.cast(parentSp:getChildByTag(i), "CCSprite")
            if sp then
                sp:removeFromParentAndCleanup(true)
                sp = nil
            end
        end
        do return end
    end
    if self.curShowMechaId ~= mechaId then
        self.curShowMechaId = mechaId
        local isblend = true
        if self.curShowMechaId == "m3" then
            isblend = false
        end
        local sp = tolua.cast(parentSp:getChildByTag(5737), "CCSprite")
        if sp then
            sp:stopAllActions()
            sp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mecha_build_"..self.curShowMechaId.."_1.png"))
        else
            sp = G_addSp(parentSp, ccp(G_getPx(self.buildSp), G_getPy(self.buildSp)), "mecha_build_"..self.curShowMechaId.."_1.png", {tag=5737, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2005})
            G_addOneEff(parentSp, ccp(G_getPx(self.buildSp), G_getPy(self.buildSp)), 10, "mecha_buildLight", {blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,anchorCcp=ccp(0.5,0.5),delay=0.1,childNum=2004,isblend=isblend})
        end

        if self.curShowMechaId == "m4" then
            sp:setScale(1.15)
        end
        
        if self.curShowMechaId ~= "m3" and self.curShowMechaId ~= "m5" then
            for i = 5738, 5739, 1 do
                local sp = tolua.cast(sp:getChildByTag(i), "CCSprite")
                if sp then
                    sp:removeFromParentAndCleanup(true)
                    sp = nil
                end
            end
        end

        local frameNum = 8
        local frameSpeed = 0.2
        if self.curShowMechaId == "m2" then
            frameNum = 11
        elseif self.curShowMechaId == "m3" then
            frameSpeed = 0.4
            frameNum = 7
            local showPos = ccp(G_getPx(self.buildSp)+5, G_getPy(self.buildSp))
            sp:setPosition(showPos)
            -- 机甲底部的阴影
            local shadowSp = G_addSp(sp, ccp(0, 0), "mecha_build_m3_shadow.png", {noTouch=true, anchorCcp=ccp(0,0), childNum=-1, tag=5738})
            -- 机甲身上的光
            G_addOneEff(sp, getCenterPoint(sp), 19, "mecha_bodyGlow_m3_", {blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1,anchorCcp=ccp(0.5,0.5),delay=1/30,childNum=1,startIdx=0,tag=5739})
        elseif self.curShowMechaId == "m4" then
            frameNum = 10
            local showPos = ccp(G_getPx(self.buildSp)-20, G_getPy(self.buildSp)+4)
            sp:setPosition(showPos)
        elseif self.curShowMechaId == "m5" then
            G_addOneEff(sp, getCenterPoint(sp), 10, "mecha_bodyGlow_m5_", {isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.2,childNum=1,startIdx=0,tag=5739})
            frameNum = 10
            local showPos = ccp(G_getPx(self.buildSp), G_getPy(self.buildSp))
            sp:setPosition(showPos)
        elseif self.curShowMechaId == "m6" then
            -- G_addOneEff(sp, getCenterPoint(sp), 10, "mecha_bodyGlow_m6_", {isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.2,childNum=1,startIdx=0,tag=5740})
            frameNum = 13
            local showPos = ccp(G_getPx(self.buildSp)-36, G_getPy(self.buildSp)-6)
            sp:setPosition(showPos)
        end
        local action = G_getImageSequenceAnimate("mecha_build_"..self.curShowMechaId.."_", 1, frameNum, frameSpeed, true)
        sp:runAction(action)
    end
end

function baseBuilding:refreshPoseidonShow(isFirst)
    if self:getStatus() ~= 1 then
        do return end
    end
    if self:getBid() ~= 126 then
        do return end
    end

    local parentSp = nil
    if self.parent and G_isNull(self.parent.sceneSp) == false then
        parentSp = self.parent.sceneSp
    end
    if parentSp == nil then
        do return end
    end
    local state = poseidonVoApi:getPoseidonBuildState()
    -- state = {2,2,2,2,2}
    if isFirst then
        G_addSp(self.buildSp,ccp(157,28),"poseidon_building_pos0_0.png",{noTouch=true,anchorCcp=ccp(0.5,0.5)})
        -- G_addSp(self.buildSp,getCenterPoint(self.buildSp),"poseidon_building.png",{noTouch=true,anchorCcp=ccp(0.5,0.5)})
        for i = 1,5 do
            G_addSp(self.buildSp,getCenterPoint(self.buildSp),"poseidon_building_pos" .. i .. "_1.png",{noTouch=true,anchorCcp=ccp(0.5,0.5),tag=1005+i})
        end
    elseif SizeOfTable(state) > 0 then
        for i = 1, 5 do
            if state[i] then
                local sp = tolua.cast(self.buildSp:getChildByTag(1005+i), "CCSprite")
                if sp then
                    G_changeSprite(sp,"poseidon_building_pos" .. i .. "_" .. state[i] .. ".png")
                end
            end
        end
    end
end

function baseBuilding:dispose()
    self.rgbv=nil
    self.needChange=nil
    self.ccprogress=nil
    self.lvTip=nil
    self.lvLb=nil
    self.parent=nil
    self.isArea=nil
    self.produceTipSp=nil
    self.curProduceTipTid=nil
    self.curProduceTipSp=nil
    self.buildAnimSp=nil
    self.specialIcon=nil
    self.fade=false

    self.grayBuildOrder = 2005  -- 建筑灰色时的层级
    self.animOrder = 4000   -- 需要在黑色夜景层级只上的建筑动画层级，目前只有码头动画需要
    self.progressOrder = 4002   -- 建筑进度条的层级
    self.nameLbOrder = 4003     -- 建筑名称、等级、可建造图标、特殊标记图标的层级

    self.tvHeader = nil     -- 远洋中心头顶文字走马灯需要的tableview

    self.cueSp=nil
    self.cueId=nil
    self.cuePic = nil
    self.cuePosX=0
    self.cuePosY=0
    self.airShipSp = nil
    self.mainBuildSpPic = nil
    self.spTb_4year = nil
    self.spTb_5year = nil
    self.moveSp = nil

    self=nil
end
