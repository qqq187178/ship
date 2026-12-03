-- 异星战略 常规类战略
alienArmsDialogTab1={}

function alienArmsDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.armsType = 1

	nc.tv = nil
	nc.tvNum = 0

    nc.cellWidth = G_VisibleSizeWidth-50
    nc.normalHeight = 155
    nc.expandIdx = {}
    nc.expandHeight = G_VisibleSizeHeight-155

    nc.expandIconBgTab = {}

	return nc
end

function alienArmsDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()
    self:refreshBranchArms()

	return self.bgLayer
end

function alienArmsDialogTab1:initTableView()

	if self.tv==nil then

        self.tvNum = SizeOfTable(alienArmsCfg.baseTree[self.armsType])

        local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
        tvBg:setContentSize(CCSize(self.cellWidth,G_VisibleSizeHeight-170-135-150))
        tvBg:setAnchorPoint(ccp(0,0))
        tvBg:setPosition(25,135+150)
        self.bgLayer:addChild(tvBg)

		local function tvCallBack(...)
		   	return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height),nil)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
		self.tv:setPosition(0,0)
		tvBg:addChild(self.tv)
		self.tv:setMaxDisToBottomOrTop(80)
	else
		local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienArmsDialogTab1:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
        if self.expandIdx["k"..idx]~=nil then
            tmpSize=CCSizeMake(self.cellWidth,self.expandHeight)
        else
            tmpSize=CCSizeMake(self.cellWidth,self.normalHeight)
        end
        return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        if idx<self.tvNum then
            self:loadCCTableViewCell(cell,idx,self.refresh)
        end
		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

--创建或刷新CCTableViewCell
function alienArmsDialogTab1:loadCCTableViewCell(cell,idx)

    local cellWidth = self.cellWidth
    local cellHeight = 0
    local expanded=false
    if self.expandIdx["k"..idx]==nil then
        expanded=false
    else
        expanded=true
    end
    if expanded then
        cellHeight = self.expandHeight
    else
        cellHeight = self.normalHeight
    end
    cell:setContentSize(CCSizeMake(cellWidth,cellHeight))

    local armsStep = idx+1
    local armsStepCfg = alienArmsVoApi:getTreeCfg(self.armsType,armsStep)

    local function cellClick(hd,fn,idx)
        if alienArmsVoApi:getArmsStepIsUnlock(armsStepCfg)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienArms_step_lockPrompt"),28)
            do return end
        end
        self:cellClick(idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("alienArms_cellbg1.png",CCRect(310, 15, 5, 5),cellClick)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50,150))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setTag(1000+idx)
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:setPosition(ccp(cellWidth/2,cellHeight-3))
    cell:addChild(backSprie,1)

    local bgWidth = backSprie:getContentSize().width
    local bgHeight = backSprie:getContentSize().height

    local stepSp = CCSprite:createWithSpriteFrameName("alienArms_mainIcon"..self.armsType..(idx+1)..".png")
    stepSp:setAnchorPoint(ccp(0,0.5))
    stepSp:setPosition(ccp(20,bgHeight/2))
    backSprie:addChild(stepSp)

    local rangeLb=GetTTFLabelWrap(getlocal("alienArms_effectRange"..self.armsType,{getlocal("alienArms_shipColor"..math.ceil(armsStepCfg.troopLevel))}),G_getLS(G_t4,16),CCSizeMake(450,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    rangeLb:setAnchorPoint(ccp(0,1))
    rangeLb:setPosition(stepSp:getPositionX()+stepSp:getContentSize().width+10,bgHeight-15)
    backSprie:addChild(rangeLb)

    if alienArmsVoApi:getArmsStepIsUnlock(armsStepCfg)==true then
        local totalLevelLb = GetTTFLabelWrap(getlocal("alienArms_stepLevel",{alienArmsVoApi:getArmsPointNum(self.armsType,armsStep)}),G_t5,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        totalLevelLb:setAnchorPoint(ccp(0,0))
        totalLevelLb:setPosition(rangeLb:getPositionX(),20)
        backSprie:addChild(totalLevelLb)
    else
        local diffY = 10
        local posX = rangeLb:getPositionX()
        local posY = rangeLb:getPositionY()-rangeLb:getContentSize().height-diffY
        local needStrTb = alienArmsVoApi:getStepUnlockNeedStr(armsStepCfg)
        for k,v in pairs(needStrTb) do
            local conditionLb = GetTTFLabelWrap(v.text,G_getLS(G_t5,18),CCSizeMake(bgWidth-180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            conditionLb:setAnchorPoint(ccp(0,1))
            conditionLb:setPosition(posX,posY)
            conditionLb:setColor(G_ColorRedFlower)
            backSprie:addChild(conditionLb)
            if v.flag==true then
                conditionLb:setColor(G_ColorEquipGreen)
            else
                conditionLb:setColor(G_ColorRedFlower)
            end
            posY = conditionLb:getPositionY() - conditionLb:getContentSize().height - diffY
        end
    end

    local addSp 
    if expanded==false then
        addSp=CCSprite:createWithSpriteFrameName("alienArms_arrow1.png")
    else
        addSp=CCSprite:createWithSpriteFrameName("alienArms_arrow2.png")
    end
    addSp:setAnchorPoint(ccp(1,0))
    addSp:setPosition(ccp(cellWidth-20,25))
    backSprie:addChild(addSp)

    if expanded==true then --显示展开信息
        local function touchHander()
        end
        local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
        exBg:setContentSize(CCSize(cellWidth-16,cell:getContentSize().height-backSprie:getContentSize().height-10+7))
        exBg:setAnchorPoint(ccp(0.5,1))
        exBg:setPosition(ccp(cellWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height+7))
        exBg:setTag(2)
        exBg:setOpacity(0)
        cell:addChild(exBg)

        self:exbgCell(exBg,idx)
    end
end

-- 显示标准信息
function alienArmsDialogTab1:exbgCell(exBg,idx)

    local bgWidth = exBg:getContentSize().width
    local bgHeight = exBg:getContentSize().height

    -- -- 加深色的背景
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- local contentBg = CCSprite:create("public/superEquip/superEquipGetBigBg.jpg")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- contentBg:setAnchorPoint(ccp(0.5,0.5))
    -- contentBg:setPosition(getCenterPoint(exBg))
    -- contentBg:setScaleX((exBg:getContentSize().width-6)/contentBg:getContentSize().width)
    -- contentBg:setScaleY((exBg:getContentSize().height-6)/contentBg:getContentSize().height)
    -- exBg:addChild(contentBg,0)

    local armsStep = idx + 1 -- 战略阶段
    local treeCfg=alienArmsVoApi:getTreeCfg(self.armsType,armsStep)
    
    -- 初始化科技模块
    local fx=65+3
    local fy=80
    local wSpace=(bgWidth-fx*2)/3
    local lineHeight=50-2
    local heightSpace=4.5

    local num=8
    local tech=treeCfg.subTree
    local bNum=1
    local eNum=alienArmsVoApi:getTreeHasArmsNum()
    if tech[bNum+2]==0 then
        num=7
    end

    local lineTb={}
    for i=1,num do
        local lType=1
        if num==7 then
            lType=0
        end
        
        lineTb[i]={}
        local lineType=1
        local color,armsId=alienArmsVoApi:getLineIsUnlock(i,lType,self.armsType,armsStep)
        local rotation=0
        local lineX,lineY
        local anchorPoint
        -- local addLength=self.lineWidth
        if i>=num-7 and i<=num-4 then
            lineType=1
            -- color=2
            rotation=0
            for k=1,3 do
                lineX,lineY=fx+(i-1)*wSpace,bgHeight-fy-lineHeight*k
                if num==7 and i==num-4 then
                    lineX,lineY=fx+wSpace/2+wSpace*2,bgHeight-fy-lineHeight*k
                end
                table.insert(lineTb[i],{lineType,color,rotation,lineX,lineY})
            end
        elseif i>=num-3 and i<=num-2 then
            if (tech[bNum+9]==nil or tech[bNum+9]==0) and (tech[bNum+10]==nil or tech[bNum+10]==0) and i==num-2 then
            else
                -- color=1
                local minNum=num-3
                for k=1,7 do
                    local isInsert=true
                    lineType=1
                    if k==3 or k==4 then
                        lineType=2
                    end
                    rotation=0
                    if k==3 or k==5 then
                        if num==7 and i==num-2 and k==5 then
                        else
                            rotation=90
                        end
                    end
                    if k==1 or k==2 then
                        if num==7 and i==num-2 then
                            if k==1 then
                                lineX,lineY=fx+wSpace*2.5,bgHeight-fy-lineHeight*4
                            elseif k==2 then
                                isInsert=false
                            end
                        else
                            lineX,lineY=fx+(k-1)*wSpace+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*4
                        end
                    elseif k==3 or k==4 then
                        if num==7 and i==num-2 then
                            isInsert=false
                        else
                            lineX,lineY=fx+(k-3)*wSpace+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*5
                        end
                    elseif k==5 then
                        lineX,lineY=fx+wSpace/2+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*5
                    elseif k==6 then
                        lineX,lineY=fx+wSpace/2+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*5.5-heightSpace
                    elseif k==7 then
                        lineX,lineY=fx+wSpace/2+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*6.5-heightSpace
                    end
                    if isInsert==true then
                        table.insert(lineTb[i],{lineType,color,rotation,lineX,lineY})
                    end
                end
            end
        elseif i==num-1 then
            if armsId and armsId~=0 then
                -- color=1
                for k=1,10 do
                    lineType=1
                    if k==3 or k==4 then
                        lineType=2
                    end
                    rotation=0
                    if k==3 or k==5 or k==6 or k==7 then
                        rotation=90
                    end
                    if k==1 or k==2 then
                        lineX,lineY=fx+wSpace/2+(k-1)*wSpace*2,bgHeight-fy-lineHeight*7.5-heightSpace
                    elseif k==3 or k==4 then
                        lineX,lineY=fx+wSpace/2+(k-3)*wSpace*2,bgHeight-fy-lineHeight*8.5-heightSpace
                    elseif k==5 or k==6 or k==7 then
                        lineX,lineY=bgWidth/2+(k-6)*wSpace/2,bgHeight-fy-lineHeight*8.5-heightSpace
                    elseif k==8 or k==9 then
                        lineX,lineY=bgWidth/2,bgHeight-fy-lineHeight*(k+1)-heightSpace*2
                    end
                    table.insert(lineTb[i],{lineType,color,rotation,lineX,lineY})
                end
            end
        elseif i==num then
            -- if (armsStep)~=SizeOfTable(treeCfg.desc) then
                -- color=1
                -- for k=1,3 do
                --     rotation=0
                --     lineX,lineY=bgWidth/2,bgHeight-fy-lineHeight*(k+10)-heightSpace*2
                --     table.insert(lineTb[i],{lineType,color,rotation,lineX,lineY})
                -- end
            -- end
        end
        for k,v in pairs(lineTb[i]) do
            local lineType,color,rotation,lineX,lineY,anchorPoint=v[1],v[2],v[3],v[4],v[5],v[6]
            -- local lineSp=self:getLine(length,color,isHorizontal,anchorPoint)
            local lineSp=self:getLine(lineType,color,rotation,anchorPoint)
            lineSp:setPosition(ccp(lineX,lineY))
            if lineType==1 and rotation==90 then
                lineSp:setScaleY(2)
            end
            exBg:addChild(lineSp,1)
        end

    end

    self.expandIconBgTab[tostring(armsStep)]={}
    for i=bNum,eNum do
        local techId=tech[i]
        local index=i-bNum

        if techId and techId~=0 then
            local tCfg=alienArmsVoApi:getArmsCfg(techId)
            if tCfg then
                local maxLv=tCfg.maxLv
                local isUnlock=alienArmsVoApi:getArmsIsUnlock(techId)
                local function clickIcon()
                    if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function closeCallBack()
                            print("closeCallBack 111")
                            if self.tv then
                                local recordPoint=self.tv:getRecordPoint()
                                self.tv:reloadData()
                                self.tv:recoverToRecordPoint(recordPoint)
                            end
                            self:refreshBranchArms()
                        end
                        alienArmsVoApi:showUpgradeSmallDialog(self.layerNum+1,self,techId,closeCallBack)
                    end
                end
                local tSize=80
                local touchIcon = LuaCCSprite:createWithSpriteFrameName("blueBg.png",clickIcon)
                local tIcon
                local iconBg
                if isUnlock==true then
                    tIcon=CCSprite:createWithSpriteFrameName(alienArmsVoApi:getArmsIconPicName(techId))
                    iconBg=CCSprite:createWithSpriteFrameName(alienArmsVoApi:getArmsIconBgPicName(techId))     
                else
                    tIcon=GraySprite:createWithSpriteFrameName(alienArmsVoApi:getArmsIconPicName(techId))
                    iconBg=GraySprite:createWithSpriteFrameName(alienArmsVoApi:getArmsIconBgPicName(techId))
                    table.insert(self.expandIconBgTab[tostring(armsStep)],tIcon)
                    table.insert(self.expandIconBgTab[tostring(armsStep)],iconBg)
                end

                local posX,posY
                if index>=0 and index<=3 then
                    if num==7 and (index==2 or index==3) then
                        posX,posY=fx+2.5*wSpace,bgHeight-fy
                    else
                        posX,posY=fx+index*wSpace,bgHeight-fy
                    end
                elseif index>=4 and index<=7 then
                    if num==7 and (index==6 or index==7) then
                        posX,posY=fx+2.5*wSpace,bgHeight-fy-lineHeight*3.5
                    else
                        posX,posY=fx+(index-4)*wSpace,bgHeight-fy-lineHeight*3.5
                    end
                elseif index>=8 and index<=9 then
                    posX,posY=fx+((1/2)+(index-8)*2)*wSpace,bgHeight-fy-lineHeight*7
                else
                    posX,posY=bgWidth/2,bgHeight-fy-lineHeight*11
                end
                tIcon:setScale(tSize/tIcon:getContentSize().height)
                tIcon:setPosition(posX,posY)
                exBg:addChild(tIcon,4)

                iconBg:setScale(tSize/iconBg:getContentSize().height)
                iconBg:setPosition(posX,posY)
                exBg:addChild(iconBg,3)
                
                touchIcon:setTouchPriority(-(self.layerNum-1)*20-3)
                touchIcon:setScale(tSize/touchIcon:getContentSize().height)
                touchIcon:setPosition(posX,posY)
                touchIcon:setVisible(false)
                exBg:addChild(touchIcon,2)

                -- 当前科技模块的等级
                local level=alienArmsVoApi:getArmsLevel(techId)
                local levelBgPicName = "alien_tech_level_bg_1.png"
                if level>=maxLv then
                    levelBgPicName = "alien_tech_level_bg_2.png"
                end
                -- 背景
                local levelBg = CCSprite:createWithSpriteFrameName(levelBgPicName)
                if levelBg then
                    levelBg:setAnchorPoint(ccp(1,0.5))
                    levelBg:setPosition(posX+tSize/2,posY-tSize/2+levelBg:getContentSize().height/2)
                    exBg:addChild(levelBg,5)

                    -- 文字
                    local str=getlocal("scheduleChapter",{level,maxLv})
                    local pNumLb=GetTTFLabel(str,17)
                    pNumLb:setAnchorPoint(ccp(0.5,0.5))
                    pNumLb:setPosition(levelBg:getPositionX()-levelBg:getContentSize().width/2,levelBg:getPositionY())
                    exBg:addChild(pNumLb,6)
                end
            end
        end
    end
end

-- 刷新特殊分支战略
function alienArmsDialogTab1:refreshBranchArms()

    if self.branchArmsBg~=nil then
        self.branchArmsBg:removeFromParentAndCleanup(true)
        self.branchArmsBg = nil
    end

    local branchCfg = alienArmsCfg.cliBranch[self.armsType]
    local function closeCallBack()
        self:refreshBranchArms()
    end
    local function clickBranch( ... )
        
    end
    self.branchArmsBg = LuaCCScale9Sprite:createWithSpriteFrameName("alienArms_cellbg2.png",CCRect(310,15,5,5),clickBranch)
    self.branchArmsBg:setContentSize(CCSizeMake(self.cellWidth+5,150))
    self.branchArmsBg:setAnchorPoint(ccp(0.5,0))
    self.branchArmsBg:setPosition(ccp(G_VisibleSizeWidth/2,125))
    self.branchArmsBg:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(self.branchArmsBg,1)

    local bgWidth = self.branchArmsBg:getContentSize().width
    local bgHeight = self.branchArmsBg:getContentSize().height

    local posX = 20
    local posY = bgHeight-5
    local branchNameLb=GetTTFLabel(getlocal("alienArms_branchArms").."：",G_t5)
    branchNameLb:setAnchorPoint(ccp(0,1))
    branchNameLb:setPosition(posX,posY)
    self.branchArmsBg:addChild(branchNameLb)

    posY = branchNameLb:getPositionY()
    
    if alienArmsVoApi:getArmsStepIsUnlock(branchCfg)==false then
        local needStrTb = alienArmsVoApi:getStepUnlockNeedStr(branchCfg)
        for k,v in pairs(needStrTb) do
            local conditionLb = GetTTFLabelWrap(v.text,G_getLS(G_t5,18),CCSizeMake(bgWidth-180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            conditionLb:setAnchorPoint(ccp(0,1))
            conditionLb:setPosition(branchNameLb:getPositionX()+branchNameLb:getContentSize().width,posY)
            conditionLb:setColor(G_ColorRedFlower)
            self.branchArmsBg:addChild(conditionLb)
            if v.flag==true then
                conditionLb:setColor(G_ColorEquipGreen)
            else
                conditionLb:setColor(G_ColorRedFlower)
            end
            posY = conditionLb:getPositionY() - conditionLb:getContentSize().height - 5
        end
    end

    local function clickEquipPosHandler(tag1,tag2,tag3)
        if alienArmsVoApi:getArmsStepIsUnlock(branchCfg)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienArms_step_lockPrompt"),28)
            do return end
        end
        alienArmsVoApi:showBranchDialog(self.layerNum+1,self.armsType,tag3,closeCallBack)
    end

    local stepSpTb = {}
    local stepSp1 = LuaCCSprite:createWithSpriteFrameName("alienArms_branchIconBg1.png",clickEquipPosHandler)
    stepSp1:setAnchorPoint(ccp(0,0.5))
    stepSp1:setPosition(posX,bgHeight/2-15)
    stepSp1:setTouchPriority(-(self.layerNum-1)*20-5)
    stepSp1:setTag(1)
    stepSp1:setScale(G_getLS(1,0.8))
    self.branchArmsBg:addChild(stepSp1)
    table.insert(stepSpTb,stepSp1)

    local stepSp2 = LuaCCSprite:createWithSpriteFrameName("alienArms_branchIconBg1.png",clickEquipPosHandler)
    stepSp2:setAnchorPoint(ccp(0,0.5))
    stepSp2:setPosition(stepSp1:getPositionX()+stepSp1:getContentSize().width+posX*3,bgHeight/2-15)
    stepSp2:setTouchPriority(-(self.layerNum-1)*20-5)
    stepSp2:setTag(2)
    stepSp2:setScale(G_getLS(1,0.8))
    self.branchArmsBg:addChild(stepSp2)
    table.insert(stepSpTb,stepSp2)

    local function listHandler()
        if alienArmsVoApi:getArmsStepIsUnlock(branchCfg)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienArms_step_lockPrompt"),28)
            do return end
        end
        alienArmsVoApi:showBranchDialog(self.layerNum+1,self.armsType,nil,closeCallBack)
    end
    local listItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",listHandler,nil,getlocal("alienArms_branch_list"),G_getLS(25,16))
    listItem:setAnchorPoint(ccp(1,0.5))
    listItem:setScale(0.85)
    listItem:setPosition(ccp(bgWidth-posX*2,bgHeight/2-15))

    local btnMenu=CCMenu:createWithItem(listItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    self.branchArmsBg:addChild(btnMenu)

    local function showIconHandler(tag)
        local sid = alienArmsVoApi:getBranchEquipSid(self.armsType,tag)
        if sid~=0 then
            local iconSp = CCSprite:createWithSpriteFrameName(alienArmsVoApi:getArmsIconPicName(sid))
            iconSp:setPosition(getCenterPoint(stepSpTb[tag]))
            stepSpTb[tag]:addChild(iconSp)
        else
            if self.parent and self.parent.createAddSp then
                self.parent:createAddSp(stepSpTb[tag])
            end
        end
    end
    showIconHandler(1)
    showIconHandler(2)
end

--点击了cell或cell上某个按钮
function alienArmsDialogTab1:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx["k"..(idx-1000)]==nil then
            self.expandIdx["k"..(idx-1000)]=idx-1000
            self.tv:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,self.expandHeight)
            if self.expandIconBgTab and self.expandIconBgTab[tostring(idx-1000+1)] then
                for k,v in pairs(self.expandIconBgTab[tostring(idx-1000+1)]) do
                    v:setVisible(false)
                end
            end
        end
    end
end

function alienArmsDialogTab1:getLine(lineType,color,rotation,anchorPoint)
    local picStr=""
    if lineType==1 then
        if color==1 then
            picStr="alienArms_treeGray1.png"
        else
            picStr="alienArms_treeYellow1.png"
        end
    else
        if color==1 then
            picStr="alienArms_treeGray2.png"
        else
            picStr="alienArms_treeYellow2.png"
        end
    end
    local line=CCSprite:createWithSpriteFrameName(picStr)
    if anchorPoint then
        line:setAnchorPoint(anchorPoint)
    end
    if rotation then
        line:setRotation(rotation)
    end
    return line
end

function alienArmsDialogTab1:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.tv = nil
	self.tvNum = nil

    self.cellWidth = nil
    self.normalHeight = nil
    self.expandIdx = nil
    self.expandHeight = nil

	self = nil
end
