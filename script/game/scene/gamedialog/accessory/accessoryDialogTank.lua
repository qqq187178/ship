accessoryDialogTank={}

function accessoryDialogTank:new(parent)
	local nc={

    partIcons={},-- 舰船零件图片

    }
    setmetatable(nc,self)
    self.__index=self
    self.posTb=nil
	self.equips={}
	self.tankID=1
	self.bgLayer=nil
	self.parent=parent
    self.tankIcon = nil
    self.nameLbW = nil

    self.isShow=false
    self.needRefresh=false
    -- require "luascript/script/game/scene/gamedialog/accessory/accessorySmallDialog"
    return nc
end

function accessoryDialogTank:init(layerNum,tankID)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.tankID=tankID

	self.equips=accessoryVoApi:getTankAccessories(self.tankID)
    
    self:initInfo() -- 平均耗费20-30毫秒

    self:initTank()

    self:addTankPart()

    self:initPos()
    
    self:initAccessory() -- 平均耗费60-80毫秒

    return self.bgLayer
end

function accessoryDialogTank:initInfo()

    local capInSet = CCRect(20, 20, 10, 10);
    local function nilFunc(hd,fn,idx)
    end
    local infoLayer =LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png",capInSet,nilFunc)
    infoLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, (G_VisibleSizeHeight-260)/3))
    infoLayer:ignoreAnchorPointForPosition(false)
    infoLayer:setTouchPriority(-(self.layerNum-1)*20-3)
    infoLayer:setAnchorPoint(ccp(0,0))
    infoLayer:setPosition(ccp(30,40))
    self.bgLayer:addChild(infoLayer)

    local unitHeight=infoLayer:getContentSize().height/7

    -- local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("attribute_title.png",capInSet,nilFunc)
    -- titleBg:setContentSize(CCSizeMake(titleBg:getContentSize().width,unitHeight*1.5))
    local titleBg = LuaCCSprite:createWithSpriteFrameName("attribute_title.png",nilFunc)
    -- titleBg:setScaleX(infoLayer:getContentSize().width/titleBg:getContentSize().width)
    titleBg:setAnchorPoint(ccp(0.5,1))
    -- titleBg:setPosition(ccp(0,infoLayer:getContentSize().height))
    titleBg:setPosition(ccp((G_VisibleSizeWidth-60)/2,infoLayer:getContentSize().height))
    infoLayer:addChild(titleBg)

    local titleLb=GetTTFLabel(getlocal("attribute_add"),28)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(infoLayer:getContentSize().width/2,infoLayer:getContentSize().height-titleBg:getContentSize().height/2))
    infoLayer:addChild(titleLb)

    local gsNum=0
    local attAdd={0,0,0,0,0,0,0,0,0,0,0,0,0,0}
    attStrTb={}

    if(self.equips~=nil)then
        for k,v in pairs(self.equips) do
            if(v~=nil)then
                gsNum=gsNum+v:getGS()+v:getGsAdd()
                local att=v:getAttWithSuccinct()
                for kk,vv in pairs(att) do
                    attAdd[kk]=attAdd[kk]+vv
                end
                
            end
        end
    end

    self.attStr={}
    self.desStr={
    "accessory_attAdd_1",
    "accessory_attAdd_2",
    "accessory_attAdd_3",
    "accessory_attAdd_4",
    "purifying_baoshang",
    "purifying_renxing",
    "purifying_tanke_add",
    "purifying_jianjiche_add",
    "purifying_huopao_add",
    "purifying_huojianche_add",
    "purifying_tanke_sub",
    "purifying_jianjiche_sub",
    "purifying_huopao_sub",
    "purifying_huojianche_sub",

    }



    for k,v in pairs(attAdd) do
        if v~=0 or k<5 then
           table.insert(self.attStr,{id=k,value=v}) 
        end
    end
    local function sortFunc(a,b)
        return a.id<b.id
    end
    table.sort(self.attStr,sortFunc)
    
    for k,v in pairs(self.attStr) do
        if(accessoryCfg.attEffect[self.attStr[k].id]==1)then
            v.value=v.value .."%"
        end
    end

    local function callBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 2
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize
            tmpSize=CCSizeMake(600,((G_VisibleSizeHeight-260)/3-65)/2)   
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            

            for k=1,2 do

                -- 加成的数值 仅包含数字
                local valueStr = self.attStr[idx*2+k].value
                if self.attStr[idx*2+k].id>4 then
                    valueStr = self.attStr[idx*2+k].value .. "%"
                end
                valueStr = "+"..valueStr
                -- 描述文字
                local detailStr = getlocal(self.desStr[self.attStr[idx*2+k].id],{""})

                local cellHeight = ((G_VisibleSizeHeight-260)/3-65)/2
                -- 属性图标
                local function iconClick()
                    -- if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    --     if G_checkClickEnable()==false then
                    --         do
                    --             return
                    --         end
                    --     else
                    --         base.setWaitTime=G_getCurDeviceMillTime()
                    --     end
                    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),detailStr,30)
                    -- end
                end
                local attackSp = LuaCCSprite:createWithSpriteFrameName("accessory_prop_"..(idx*2+k)..".png",iconClick)
                local iconScale= 70/attackSp:getContentSize().width
                attackSp:setAnchorPoint(ccp(0,0.5))
                attackSp:setPosition(ccp((k-1)*275,cellHeight/2))
                attackSp:setScale(iconScale)
                attackSp:setTouchPriority(-(self.layerNum-1)*20-4)
                cell:addChild(attackSp)

                -- 加成文字  GetTTFLabelWrap
                local detailLb=GetTTFLabel(detailStr,20)
                detailLb:setAnchorPoint(ccp(0,0))
                detailLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2+4))
                cell:addChild(detailLb)

                local attLb=GetTTFLabel(valueStr,20)
                attLb:setAnchorPoint(ccp(0,1))
                attLb:setPosition(ccp(attackSp:getPositionX()+attackSp:getContentSize().width*iconScale+3,cellHeight/2-4))
                cell:addChild(attLb)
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
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,unitHeight*7-70),nil)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tv:setPosition(ccp(25,15))
    tv:setAnchorPoint(ccp(0.5,0))
    infoLayer:addChild(tv)
    tv:setMaxDisToBottomOrTop(120)
    self.tv=tv

    local fontSize = 26
    if G_getCurChoseLanguage()=="ru" then
        fontSize = 22
    end
    self.gsLb= GetTTFLabel("("..getlocal("accessory_gsAdd",{gsNum})..")",fontSize)
    self.gsLb:setAnchorPoint(ccp(0,0.5))
    self.gsLb:setPosition(ccp(-100,-100))
    self.gsLb:setColor(G_ColorYellowPro)
    self.gsLb:setVisible(false)
    self.bgLayer:addChild(self.gsLb,1)

    
    
end

function accessoryDialogTank:initTank()
    local nameStr
    if(self.tankID==1)then
        nameStr=getlocal("tanke")
    elseif(self.tankID==2)then
        nameStr=getlocal("jianjiche")
    elseif(self.tankID==3)then
        nameStr=getlocal("zixinghuopao")
    else
		nameStr=getlocal("huojianche")
    end

    local nameFontSize = 26
    if G_getCurChoseLanguage()=="ru" then
        nameFontSize = 23
    end
    nameStr = nameStr
    local nameLb=GetTTFLabel(nameStr,nameFontSize)
    -- nameLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-190))
    nameLb:setAnchorPoint(ccp(0.5,0.5))
    nameLb:setPosition(ccp(nameLb:getContentSize().width/2 + 35,G_VisibleSizeHeight-180))
    self.bgLayer:addChild(nameLb)

    if self.gsLb then
        self.gsLb:setPosition(ccp(nameLb:getPositionX()+nameLb:getContentSize().width/2+3,nameLb:getPositionY()))
        self.gsLb:setVisible(true)
    end

    -- 添加舰队背景
    local tankIconBg = CCSprite:createWithSpriteFrameName("accessory_ship_bg.png")
    tankIconBg:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(tankIconBg)

    self.nameLbW = nameLb:getContentSize().width + 40
	local function nilFunc()
	end
	local tankIcon=CCSprite:createWithSpriteFrameName("LineTank"..self.tankID..".png")
    -- local tankIcon=CCSprite:createWithSpriteFrameName("LineTank1.png")
    tankIcon:setOpacity(125)
	self.bgLayer:addChild(tankIcon)
	tankIcon:setAnchorPoint(ccp(0.5,0.5))
	if(G_isIphone5() == true or G_isIphoneX() == true)then
		tankIcon:setScale(1.1)
    else
        tankIcon:setScale(0.9)
	end
    -- local posY=(G_VisibleSizeHeight-155-((G_VisibleSizeHeight-160)/3+40))/2+(G_VisibleSizeHeight-160)/3+40
    local posY=(G_VisibleSizeHeight-((G_VisibleSizeHeight-260)/3+40))/2+(G_VisibleSizeHeight-260)/3+40 + 20
	tankIcon:setPosition(ccp(G_VisibleSizeWidth/2,posY))
    self.tankIcon = tankIcon
    
    tankIconBg:setPosition(ccp(G_VisibleSizeWidth/2,posY))
end

function accessoryDialogTank:initPos()
	local centerX=G_VisibleSizeWidth/2
    local centerY=(G_VisibleSizeHeight-155-((G_VisibleSizeHeight-260)/3+40))/2+(G_VisibleSizeHeight-260)/3+40
    local tankWidth=248
    local tankHeight=168
    if(G_isIphone5()==false and G_isIphoneX() == false)then
        tankWidth=tankWidth*0.9
        tankHeight=tankHeight*0.9
    end
	local leftX=centerX-tankWidth
	local midLeftX=centerX-80
    local midRightX=centerX+80
	local rightX=centerX+tankWidth
	local upY=centerY+tankHeight
	local midUpY=centerY+tankHeight-90
	local midBtmY=centerY-tankHeight+90
	local btmY=centerY-tankHeight
	self.posTb={}
	-- self.posTb[1]=ccp(leftX,midBtmY)
	-- self.posTb[2]=ccp(rightX,midUpY)
	-- self.posTb[3]=ccp(midLeftX,upY)
	-- self.posTb[4]=ccp(leftX,midUpY)
	-- self.posTb[5]=ccp(rightX,midBtmY)
	-- self.posTb[6]=ccp(midRightX,btmY)
	-- self.posTb[7]=ccp(midLeftX,btmY)
	-- self.posTb[8]=ccp(midRightX,upY)
    local W = (G_VisibleSizeWidth - 40 * 2)/4
    local H = (G_VisibleSizeHeight-260)/3 + 40
    self.posTb[1]=ccp(20 + 30 + W/2,H + 150)
    self.posTb[2]=ccp(20 + 30 + W/2 + W,H + 150)
    self.posTb[3]=ccp(20 + 30 + W/2 + W*2,H + 150)
    self.posTb[4]=ccp(20 + 30 + W/2 + W*3,H + 150)

    self.posTb[5]=ccp(20 + 30 + W/2,H + 50)
    self.posTb[6]=ccp(20 + 30 + W/2 + W,H + 50)
    self.posTb[7]=ccp(20 + 30 + W/2 + W*2,H + 50)
    self.posTb[8]=ccp(20 + 30 + W/2 + W*3,H + 50)
end

--添加舰船装备配件的部件
function accessoryDialogTank:addTankPart()
    for k=1,8 do
        local index = self.tankID*100+k
        local pos = accessoryPosCfg[index]
        if pos then
            pos = CCPointMake(pos.x,pos.y)
            local aVo=self.equips["p"..k]
            if aVo~=nil and self.partIcons[k]==nil then
                local aIcon = CCSprite:createWithSpriteFrameName("LineTank"..self.tankID.."_"..k..".png")
                aIcon:setAnchorPoint(ccp(0.5,0.5))
                aIcon:setPosition(pos)
                -- aIcon:setOpacity(255)
                self.tankIcon:addChild(aIcon)
                self.partIcons[k] = aIcon

                local fadeOut = CCFadeTo:create(0.35,50)
                local fadeIn = CCFadeTo:create(0.35,255)
                -- 渐显渐隐
                local fadeSeq = CCSequence:createWithTwoActions(fadeOut,fadeIn)
                -- 重复三次
                local repeatByTimes = CCRepeat:create(fadeSeq,5)
                aIcon:runAction(repeatByTimes)
            end
        end
    end
end

function accessoryDialogTank:initAccessory()
	self.icons={}
	for k,v in pairs(self.posTb) do
		local aVo=self.equips["p"..k]
		local aIcon
		local function onClickIcon(hd,fn,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
 			self:showAccessoryDetail(tag)
		end
		local function onClickLock(hd,fn,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
			if(tag>accessoryCfg.unLockPart)then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),30)
			else
				local unlockLv=accessoryCfg.partUnlockLv[tag]
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_part_unlock_desc",{unlockLv}),30)
			end
		end
		local function onClickEmptyGrid()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
			self:onClickEmptyGrid(k)
		end

		if(aVo~=nil)then
            aIcon=accessoryVoApi:getAccessoryIcon(aVo.type,80,80,onClickIcon)
            local rankTip=CCSprite:createWithSpriteFrameName("IconLevel.png")
            local rankLb=GetTTFLabel(aVo.rank,30)
			rankLb:setPosition(ccp(rankTip:getContentSize().width/2,rankTip:getContentSize().height/2))
			rankTip:addChild(rankLb)
			rankTip:setScale(0.5)
			rankTip:setAnchorPoint(ccp(0,1))
			rankTip:setPosition(ccp(4,95))
			aIcon:addChild(rankTip)

			local lvLb=GetTTFLabel("Lv. "..aVo.lv,20)
			lvLb:setAnchorPoint(ccp(1,0))
			lvLb:setPosition(ccp(90,8))
			aIcon:addChild(lvLb)

            local capInSet = CCRect(5, 5, 1, 1)
            local function nilFunc()
            end
            local lvLbBg =LuaCCScale9Sprite:createWithSpriteFrameName("IconBgNum.png",capInSet,nilFunc)
            lvLbBg:setContentSize(CCSizeMake(lvLb:getContentSize().width+6,lvLb:getContentSize().height+2))
            lvLbBg:setPosition(ccp(lvLb:getContentSize().width/2,lvLb:getContentSize().height/2))
            lvLb:addChild(lvLbBg,-1)

            if(aVo.bind==1)then
				local blingSp=CCSprite:createWithSpriteFrameName("accessoryBling.png")
				blingSp:setOpacity(0)
				blingSp:setPosition(aIcon:getContentSize().width/2,aIcon:getContentSize().height - blingSp:getContentSize().height/4 - 5)
				aIcon:addChild(blingSp)
				local fadeIn=CCFadeIn:create(0.6)
				local moveTo1=CCMoveTo:create(0.6,ccp(aIcon:getContentSize().width/2,aIcon:getContentSize().height/2 - 5))
				local fadeInArr=CCArray:create()
				fadeInArr:addObject(fadeIn)
				fadeInArr:addObject(moveTo1)
				local fadeInSpawn=CCSpawn:create(fadeInArr)
				local fadeOut=CCFadeOut:create(0.6)
				local moveTo2=CCMoveTo:create(0.6,ccp(aIcon:getContentSize().width/2,blingSp:getContentSize().height/4 - 5))
				local fadeOutArr=CCArray:create()
				fadeOutArr:addObject(fadeOut)
				fadeOutArr:addObject(moveTo2)
				local fadeOutSpawn=CCSpawn:create(fadeOutArr)
				local delay=CCDelayTime:create(0.8)
				local function onMoveEnd()
					blingSp:setPosition(aIcon:getContentSize().width/2,aIcon:getContentSize().height - blingSp:getContentSize().height/4 - 5)
				end
				local moveEndFunc=CCCallFunc:create(onMoveEnd)
				local acArr=CCArray:create()
				acArr:addObject(fadeInSpawn)
				acArr:addObject(fadeOutSpawn)
				acArr:addObject(delay)
				acArr:addObject(moveEndFunc)
				local seq=CCSequence:create(acArr)
				local repeatForever=CCRepeatForever:create(seq)
				blingSp:runAction(repeatForever)
				if(aVo:getConfigData("quality")>3 and base.accessoryTech==1)then
					local techTip=CCSprite:createWithSpriteFrameName("IconLevelBlue.png")
					local techLb=GetTTFLabel(aVo.techLv or 0,30)
					techLb:setPosition(getCenterPoint(techTip))
					techTip:addChild(techLb)
					techTip:setScale(0.5)
					techTip:setAnchorPoint(ccp(1,1))
					techTip:setPosition(ccp(98,100))
					aIcon:addChild(techTip)
                    local partIcon = tolua.cast(aIcon:getChildByTag(66),"CCSprite")
                    if partIcon then
                        partIcon:setVisible(false)
                    end
				end
			end
		else
			if(accessoryVoApi:checkPartUnlock(k))then
                aIcon=GetBgIcon("accessoryshadow"..self.tankID.."_"..k..".png",onClickEmptyGrid,nil,80,80)
                if(accessoryVoApi.unUsedAccessory~=nil and accessoryVoApi.unUsedAccessory["t"..self.tankID]~=nil and accessoryVoApi.unUsedAccessory["t"..self.tankID]["p"..k]~=nil)then
                    local capInSet1 = CCRect(17, 17, 1, 1)
                    local function touchClick()
                    end
                    local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
                    newsIcon:setScale(0.5)
                    newsIcon:setPosition(ccp(70,70))
                    aIcon:addChild(newsIcon)
                end
			else
                aIcon=GetBgIcon("accessoryshadow"..self.tankID.."_"..k..".png",onClickLock,nil,80,80)
                local lockIcon=CCSprite:createWithSpriteFrameName("LockIcon.png")
                lockIcon:setScale(45/lockIcon:getContentSize().width)
                lockIcon:setPosition(ccp(40,40))
                aIcon:addChild(lockIcon)
                if(k<=accessoryCfg.unLockPart)then
                    local unlockLb=GetTTFLabel(getlocal("fightLevel",{accessoryCfg.partUnlockLv[k]}),20)
                    unlockLb:setAnchorPoint(ccp(0.5,0))
                    unlockLb:setPosition(ccp(40,2))
                    unlockLb:setColor(G_ColorYellowPro)
                    aIcon:addChild(unlockLb)
                end
			end
		end
        aIcon:setTouchPriority(-(self.layerNum-1)*20-3)
		aIcon:setIsSallow(true)
		aIcon:setTag(k)
        aIcon:setPosition(v)
        self.bgLayer:addChild(aIcon,1)
        self.icons[k]=aIcon

        -- 添加配件icon前方的序号  ②③④⑤⑥⑦⑧
        local indexLb = GetTTFLabel(getlocal("accessory_icon_index_"..k),32)
        indexLb:setColor(G_ColorAccessoryIndex)
        indexLb:setPosition(ccp(v.x-50-indexLb:getContentSize().width/2-4,v.y))
        self.bgLayer:addChild(indexLb,1)
 	end
end

function accessoryDialogTank:refreshInfo()
    local gsNum=0
    local attAdd={0,0,0,0,0,0,0,0,0,0,0,0,0,0}

    if(self.equips~=nil)then
        for k,v in pairs(self.equips) do
            if(v~=nil)then
                gsNum=gsNum+v:getGS()+v:getGsAdd()
                local att=v:getAttWithSuccinct()
                for kk,vv in pairs(att) do
                    attAdd[kk]=attAdd[kk]+vv
                end
            end
        end
    end

    self.attStr={}
    for k,v in pairs(attAdd) do
        if v~=0 or k<5 then
           table.insert(self.attStr,{id=k,value=v}) 
        end
    end
    local function sortFunc(a,b)
        return a.id<b.id
    end
    table.sort(self.attStr,sortFunc)

    for k,v in pairs(self.attStr) do
        if(accessoryCfg.attEffect[self.attStr[k].id]==1)then
            v.value=v.value .."%"
        end
    end
    self.tv:reloadData()
    self.gsLb:setString("("..getlocal("accessory_gsAdd",{gsNum})..")")
end

function accessoryDialogTank:refresh()
    self.needRefresh=false
	for k,v in pairs(self.icons) do
		if(v~=nil)then
			self.bgLayer:removeChild(v,true)
			self.icons[k]=nil
		end
	end
    self.equips=accessoryVoApi:getTankAccessories(self.tankID)
    if self.partIcons ~= nil then
        for k,v in pairs(self.partIcons) do
            if v~=nil and self.equips["p"..k]==nil then
                v:removeFromParentAndCleanup(true)
                -- table.remove(self.partIcons,k)
                v = nil
                self.partIcons[k] = nil
            end
        end
    end
	self.icons=nil
	-- self.equips=accessoryVoApi:getTankAccessories(self.tankID)
	self:refreshInfo()
	self:initAccessory()
    self:addTankPart()
end

function accessoryDialogTank:showAccessoryDetail(index)
	-- local aVo=self.equips["p"..index]
	-- if(aVo~=nil)then

	-- 	local smallDialog=accessorySmallDialog:new()
	-- 	smallDialog:init(self.layerNum+1,aVo,nil,self.parent,self.tankID,index)
	-- end

    local aVo=self.equips["p"..index]
    if(aVo~=nil)then
        self.isShow=false
        local function onCloseOperate(event,data)
            self.isShow=true
            if(self.needRefresh)then
                self:refresh()
            end
            eventDispatcher:removeEventListener("accessory.dialog.closeOperate",onCloseOperate)
        end
        eventDispatcher:addEventListener("accessory.dialog.closeOperate",onCloseOperate)
        accessoryVoApi:showOprateDialog(self.layerNum+1,self.tankID,index)
    end
end

function accessoryDialogTank:onClickEmptyGrid(part)
	local abag=accessoryVoApi:getAccessoryBag()
	if(abag~=nil and #abag>0)then
		local maxQuality=0
        local maxRank=0
        local maxLv=0
		local maxAccessory=nil
		for k,v in pairs(abag) do
			if(v:getConfigData("tankID")==self.tankID and v:getConfigData("part")==part)then
				local quality=tonumber(v:getConfigData("quality"))
                if(quality>maxQuality)then
                    maxQuality=quality
                    maxRank=v.rank
                    maxLv=v.lv
                    maxAccessory=v
                elseif(quality==maxQuality)then
                    if(v.rank>maxRank)then
                        maxRank=v.rank
                        maxLv=v.lv
                        maxAccessory=v
                    elseif(v.rank==maxRank)then
                        if(v.lv>maxLv)then
                            maxLv=v.lv
                            maxAccessory=v
                        end
                    end
                end
			end
		end
		if(maxAccessory~=nil)then
            local type=0
            if accessoryVoApi:succinctIsOpen() then
                type=2
            end
            accessoryVoApi:showSmallDialog(self.layerNum+1,1,maxAccessory,self.parent,nil,nil,type)
            do return end
		end
	end
	local fbag=accessoryVoApi:getFragmentBag()
	if(fbag~=nil and #fbag>0)then
		local maxQuality=0
		local multiFragmentNum=0
		local maxFragment=nil
		for k,v in pairs(fbag) do
			if(v:getConfigData("output")=="")then
				multiFragmentNum=v.num
			elseif(tonumber(v:getConfigData("quality"))>maxQuality)then
				local aCfg=accessoryCfg.aCfg[v:getConfigData("output")]
				if(aCfg.tankID==tankStr and aCfg.part==partStr and v.num+multiFragmentNum>=tonumber(v:getConfigData("composeNum")))then
					maxQuality=tonumber(v:getConfigData("quality"))
					maxFragment=v
				end
			end
		end
		if(maxFragment~=nil)then
		    accessoryVoApi:showSmallDialog(self.layerNum+1,2,maxFragment,self.parent)
			do return end
		end
	end
	local function onConfirm()
        -- 提示去打补给线，点击确定直接跳转到补给线
        if(playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{accessoryCfg.accessoryUnlockLv}),30)
        else
            -- 这里第二个参数为true，则补给线页面不重新加载配件的plist
            accessoryVoApi:showSupplyDialog(self.layerNum+1,true)
        end
		-- self.parent.parent:tabClick(1)
	end
	smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("accessory_no_accessory_tip"),nil,self.layerNum+1)
end

function accessoryDialogTank:dispose()
    base:removeFromNeedRefresh(self)
	self.posTb=nil
	self.equips=nil
	self.tankID=nil
	self.size=nil
    self.bgLayer=nil
    self.parent=nil
    self.partIcons=nil

    self.isShow=nil
    self.needRefresh=nil
end