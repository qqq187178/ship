--组件芯片激活/进化小面板
tacticalChipUpSDialog=smallDialog:new()

function tacticalChipUpSDialog:new(tPos,chipIndex)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.dialogWidth=600
	self.dialogHeight=550
    self.tPos = tPos--组件位位置
    self.chipIndex = chipIndex--芯片位置
    self.chipId = nil--芯片id
    self.doCallBack = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")--升级箭头
    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")
	return nc
end

function tacticalChipUpSDialog:init(layerNum,doCallBack)
	self.isTouch=nil
	self.layerNum=layerNum
    self.doCallBack = doCallBack
	local function nilFunc()
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),nilFunc)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg

	self.dialogHeight =self:showContent()
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self:show()
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end

    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	touchDialogBg:setContentSize(G_VisibleSize)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function tacticalChipUpSDialog:showContent()
    local fontSize = 25
    if G_isLongLanguage()==true then
        fontSize=18
    end
    local panelH = 60
    local chipId,chipStatus = tacticalVoApi:getChipByPosAndIndex(self.tPos,self.chipIndex)
    if chipId and chipId ~= 0 then
        self.chipId = chipId
        local chipCfg = tacticalVoApi:getChipCfgById(self.chipId)
        local upStr,upStr2
        local costFragmentId,costFragmentNum --激活或进阶消耗的芯片碎片的id和数量
        local nextChipId,nextChipCfg
        if chipStatus == 1 then--进阶
            upStr = getlocal("tactical_do2")
            upStr2 = getlocal("tactical_chip_afterUp")
            if chipCfg.needDebris and chipCfg.needNum then
                costFragmentId = chipCfg.needDebris
                costFragmentNum = chipCfg.needNum
            end

            if chipCfg.nextId and tacticalVoApi:checkChipColorIsMax(self.chipId) == false then
                nextChipId = chipCfg.nextId
                nextChipCfg = tacticalVoApi:getChipCfgById(nextChipId)
            end
        else--激活
            upStr = getlocal("tactical_do1")
            upStr2 = getlocal("tactical_chip_afterActive")
            costFragmentId,costFragmentNum = tacticalVoApi:getChipActiveCost(self.tPos,self.chipIndex)
            nextChipId = chipId
            nextChipCfg = chipCfg
        end
        --拥有的芯片碎片的数量
        local hadNum = tacticalVoApi:getChipFragmentNumById(costFragmentId)
        local moreNum = 0
        if costFragmentNum and hadNum > costFragmentNum then
            moreNum = hadNum - costFragmentNum
        end
        tacticalVoApi:setAutoDecomposeData(costFragmentId,moreNum)

        local function callBack()
            if self.doCallBack then
                self:doCallBack()
            end
            self:close()
        end

        local function gotoUpgrade(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if chipStatus == 1 then
                tacticalVoApi:chipUp(self.tPos,self.chipIndex,callBack)
            else
                tacticalVoApi:chipUnlock(self.tPos,self.chipIndex,callBack)
            end
        end
        local upItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",gotoUpgrade,nil,upStr,25,101)
        local upMenu=CCMenu:createWithItem(upItem)
        upMenu:setPosition(ccp(self.dialogWidth/2,panelH))
        upMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(upMenu)
        if chipStatus == -1 then
            upItem:setEnabled(false)
        end

        panelH = panelH + 60

        local chipH = 200

        local typeTbAfterSort = tacticalVoApi:getTypeTbBysortAddValueTb(chipCfg.attAll)
        local lineNum = math.ceil(SizeOfTable(typeTbAfterSort)/2)
        self.attBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
        self.attBg:setAnchorPoint(ccp(0.5,0))
        self.attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,chipH+200))
        self.attBg:setPosition(ccp(self.dialogWidth/2,panelH))
        self.bgLayer:addChild(self.attBg)

        panelH = panelH + self.attBg:getContentSize().height + 10
        
        local costLb = GetTTFLabel(getlocal("activity_xuyuanlu_costGolds",{""}),G_t4)
        costLb:setAnchorPoint(ccp(0,0.5))
        costLb:setPosition(5,chipH/2)
        self.attBg:addChild(costLb)

        local costSp = tacticalVoApi:getChipFragmentIconById(costFragmentId)
        costSp:setAnchorPoint(ccp(0,0.5))
        costSp:setPosition(ccp(costLb:getPositionX()+costLb:getContentSize().width+5,chipH/2))
        self.attBg:addChild(costSp)

        local cFName,cFNameColor = tacticalVoApi:getChipFragmentNameById(costFragmentId)
        local costNameLb=GetTTFLabelWrap(cFName,20,CCSize(self.dialogWidth-costSp:getPositionX() - costSp:getContentSize().width - 10, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        costNameLb:setAnchorPoint(ccp(0,1))
        costNameLb:setPosition(costSp:getPositionX() + costSp:getContentSize().width + 10,costSp:getPositionY() + costSp:getContentSize().height/2)
        self.attBg:addChild(costNameLb)
        costNameLb:setColor(cFNameColor)

        local numLb=GetTTFLabel(hadNum.."/"..costFragmentNum,20)
        numLb:setAnchorPoint(ccp(0,0))
        if(hadNum<costFragmentNum)then
            numLb:setColor(G_ColorRed)
            upItem:setEnabled(false)
        else
            numLb:setColor(G_ColorGreen)
        end
        numLb:setPosition(ccp(costNameLb:getPositionX(),costSp:getPositionY() - costSp:getContentSize().height/2))
        self.attBg:addChild(numLb)


        local lineSp=CCSprite:createWithSpriteFrameName("aD_bgLight.png")
        lineSp:setPosition(ccp(self.attBg:getContentSize().width/2,chipH))
        self.attBg:addChild(lineSp)

        local curAttLb = GetTTFLabel(getlocal("newhero_hero_detail"),G_t4)
        curAttLb:setAnchorPoint(ccp(0.5,0.5))
        self.attBg:addChild(curAttLb)
        curAttLb:setPosition(ccp(180,self.attBg:getContentSize().height - 30))

        local nextAttLb = GetTTFLabel(upStr2,G_t4)
        nextAttLb:setAnchorPoint(ccp(0.5,0.5))
        self.attBg:addChild(nextAttLb)
        nextAttLb:setPosition(ccp(self.attBg:getContentSize().width - 200,self.attBg:getContentSize().height - 30))

        local isMoved=false
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return SizeOfTable(typeTbAfterSort)
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(self.attBg:getContentSize().width,60)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()
                
                local valueType = typeTbAfterSort[idx+1]
                local name,pic,picBg = tacticalVoApi:getAddValueInfo(valueType)
                local posY = 30
                local icon
                if picBg then
                    icon = CCSprite:createWithSpriteFrameName(picBg)
                    local addIcon = CCSprite:createWithSpriteFrameName(pic)
                    addIcon:setAnchorPoint(ccp(0.5,0.5))
                    addIcon:setPosition(getCenterPoint(icon))
                    icon:addChild(addIcon)
                else
                    icon = CCSprite:createWithSpriteFrameName(pic)
                end
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setScale(50/icon:getContentSize().width)
                icon:setPosition(ccp(60,posY))
                cell:addChild(icon)

                local nameLb = GetTTFLabel(getlocal(name),G_t6)
                nameLb:setAnchorPoint(ccp(0.5,0.5))
                nameLb:setPosition(curAttLb:getPositionX(),posY)
                -- nameLb:setColor(G_ColorBlue)
                cell:addChild(nameLb)
                
                local curValueStr,nextValueStr

                if chipStatus == 1 then
                    if valueType=="first" or valueType=="troopsAdd" or valueType=="arp" or valueType=="armor" then --先手值和带兵量不是百分比
                        curValueStr=(chipCfg.attAll[valueType] or 0)
                    else
                        curValueStr=((chipCfg.attAll[valueType] or 0)*100).."%"
                    end
                else
                    curValueStr=0
                end

                local valueLb = GetTTFLabel("+"..curValueStr,G_t6)
                valueLb:setAnchorPoint(ccp(0.5,0.5))
                valueLb:setPosition(nextAttLb:getPositionX(),posY)
                cell:addChild(valueLb)
                if nextChipCfg then
                    local upSp = CCSprite:createWithSpriteFrameName("heroArrowRight.png")
                    upSp:setAnchorPoint(ccp(0.5,0.5))
                    upSp:setPosition(ccp(nextAttLb:getPositionX(),valueLb:getPositionY()))
                    cell:addChild(upSp)

                    valueLb:setAnchorPoint(ccp(1,0.5))
                    valueLb:setPositionX(upSp:getPositionX() - upSp:getContentSize().width/2 - 5)

                    if valueType=="first" or valueType=="troopsAdd" or valueType=="arp" or valueType=="armor" then --先手值和带兵量不是百分比
                        nextValueStr=(nextChipCfg.attAll[valueType] or 0)
                    else
                        nextValueStr=((nextChipCfg.attAll[valueType] or 0)*100).."%"
                    end

                    local valueLbNext = GetTTFLabel("+"..nextValueStr,G_t6)
                    valueLbNext:setAnchorPoint(ccp(0,0.5))
                    valueLbNext:setPosition(upSp:getPositionX() + upSp:getContentSize().width/2 + 5,valueLb:getPositionY())
                    cell:addChild(valueLbNext)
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
        local hd= LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.attBg:getContentSize().width,self.attBg:getContentSize().height - 60 - chipH),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        tv:setPosition(ccp(0,chipH))
        self.attBg:addChild(tv)
        tv:setMaxDisToBottomOrTop(80)


        local lbDescription=GetTTFLabelWrap(getlocal("tactical_chip_attTip"),fontSize,CCSize(self.dialogWidth - 40, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        lbDescription:setAnchorPoint(ccp(0,0))
        lbDescription:setPosition(20,panelH)
        self.bgLayer:addChild(lbDescription)

        panelH = panelH + lbDescription:getContentSize().height + 10
        
        local chipIcon = tacticalVoApi:getChipIconById(self.chipId,chipStatus)
        chipIcon:setAnchorPoint(ccp(0.5,0.5))
        chipIcon:setPosition(ccp(150,panelH + chipIcon:getContentSize().height/2))
        self.bgLayer:addChild(chipIcon)

        local upSp = CCSprite:createWithSpriteFrameName("acc_right_director.png")
        upSp:setAnchorPoint(ccp(0.5,0.5))
        upSp:setPosition(ccp(self.dialogWidth/2,chipIcon:getPositionY()))
        self.bgLayer:addChild(upSp)

        local chipUpIcon = tacticalVoApi:getChipIconById(nextChipId,1)
        chipUpIcon:setAnchorPoint(ccp(0.5,0.5))
        chipUpIcon:setPosition(ccp(self.dialogWidth-150,chipIcon:getPositionY()))
        self.bgLayer:addChild(chipUpIcon)


        panelH = panelH + chipIcon:getContentSize().height + 20

        local cName = tacticalVoApi:getChipNameById(self.chipId)
        local chipNameLb = GetTTFLabel(cName,G_t4)
        chipNameLb:setAnchorPoint(ccp(0.5,0.5))
        chipNameLb:setPosition(ccp(self.dialogWidth/2, panelH+23))
        self.bgLayer:addChild(chipNameLb)

        panelH = panelH + 46
    end
    return panelH
end

function tacticalChipUpSDialog:tick()  
end

function tacticalChipUpSDialog:dispose()
    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")
	self.dialogWidth=nil
	self.dialogHeight=nil
    self.tPos = nil
    self.chipIndex = nil
    self.chipId = nil
    self.doCallBack = nil
	self = nil
end
