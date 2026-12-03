dormitoryBookDialog = smallDialog:new()

function dormitoryBookDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function dormitoryBookDialog:init(layerNum,dialogSize,acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("dormitory_windowBg.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_book"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-24)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("dormitory_cha.png","dormitory_cha.png","dormitory_cha.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    self.bookNode = CCNode:create()
    self.bookNode:setPosition(0,0)
    self.bgLayer:addChild(self.bookNode)
    self.setNode = CCNode:create()
    self.setNode:setPosition(0,0)
    self.bgLayer:addChild(self.setNode)

    self.attrNode = CCNode:create()
    self.attrNode:setPosition(0,0)
    self.bookNode:addChild(self.attrNode)

    -- self.curTab = 1
    local bookCb = function()
        -- self.curTab = 1
        self.bookNode:setPosition(0,0)
        self.setNode:setPosition(9999,0)
    end

    local setCb = function()
        -- self.curTab = 2
        self.bookNode:setPosition(9999,0)
        self.setNode:setPosition(0,0)
    end

    local btnStrTb = {
        {tabText = getlocal("dormitory_furnBook")},
        {tabText = getlocal("dormitory_furnSet")},
    }

    local tabCb = function(idx)
        if idx == 1 then
            bookCb()
        elseif idx == 2 then
            setCb()
        end
    end
    local multiTab = G_createMultiTabbed(btnStrTb, tabCb, "dormitory_tabbtn2.png", "dormitory_tabbtn1.png", 4,22,{col1=ccc3(255,255,255),col2=ccc3(112,148,163)})
    multiTab:setTabTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiTab:setTabPosition(56, self.bgSize.height-100)
    multiTab:setParent(self.bgLayer, 2)
    multiTab:tabClick(1)

    self.curStyle = 1
    self.curQuality = 1

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #dormitoryVoApi:getStyleList()
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(120,100)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            G_addSp(cell,ccp(60,50),"iconBg_blue.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
            local point = G_addSp(cell,ccp(60,45),"dormitory_stylePoint.png",{anchorCcp=ccp(0.5,0.5)})
            point:setVisible(idx+1 == self.curStyle)
            local styleCb = function()
                self.curStyle = idx+1
                self.curList = dormitoryVoApi:getScreenedFurnForBook(0,self.curQuality,self.curStyle)
                self.tv:reloadData()
                self.tv2:reloadData()
                self.styleBtnList:reloadData()
                self.qualityList:reloadData()
                self.styleNumLb:setString(getlocal("dormitory_dqysj",{getlocal("dormitory_style"..self.curStyle),dormitoryVoApi:getStyleNum(self.curStyle),dormitoryVoApi:getStyleTotalNum(self.curStyle)}))
                self.attrNode:removeAllChildrenWithCleanup(true)
                
                local attr = dormitoryVoApi:getAllAttr(self.curStyle,self.curQuality)
                local posTb = #attr == 1 and {
                    ccp(280,90)
                } or {
                    ccp(160,90),
                    ccp(420,90)
                }
                for k,v in pairs(attr) do
                    local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
                    nameStr:setPosition(posTb[k].x,posTb[k].y)
                    self.attrNode:addChild(nameStr)
                    valueStr:setPosition(posTb[k].x+nameStr:getContentSize().width*0.7,posTb[k].y)
                    self.attrNode:addChild(valueStr)
                end
            end
            local styleBtn,menu = G_addBtn(cell,self.layerNum,ccp(60,50),"","dormitory_style"..(idx+1)..".png","dormitory_style"..(idx+1)..".png",styleCb,{anchorCcp=ccp(0.5,0.5),scale=0.6})
            if idx+1 ~= self.curStyle then
                menu:setColor(ccc3(135,135,135))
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
    local hd1 = LuaEventHandler:createHandler(cb1)
    self.styleBtnList = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(360,100),nil)
    self.styleBtnList:setAnchorPoint(ccp(0,0))
    self.styleBtnList:setPosition(140,self.bgSize.height-200)
    self.bgLayer:addChild(self.styleBtnList)

    self:initBook()
    self:initSet()
    self.setNode:setPosition(9999,0)

    return self.dialogLayer
end

function dormitoryBookDialog:initBook()
    self.styleNumLb = G_addWrapLb(self.bookNode,ccp(320,self.bgSize.height-220),getlocal("dormitory_dqysj",{getlocal("dormitory_style"..self.curStyle),dormitoryVoApi:getStyleNum(self.curStyle),dormitoryVoApi:getStyleTotalNum(self.curStyle)}),G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    local cb2 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 6
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(80,120)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            G_addSp(cell,ccp(50,60),"dormitory_qualityBg.png",{anchorCcp=ccp(0.5,0.5)})
            local point = G_addSp(cell,ccp(50,45),"dormitory_qualityPoint.png",{anchorCcp=ccp(0.5,0.5)})
            point:setVisible(idx+1 == self.curQuality)
            local qualityCb = function()
                self.curQuality = idx+1
                self.curList = dormitoryVoApi:getScreenedFurnForBook(0,self.curQuality,self.curStyle)
                self.tv:reloadData()
                self.qualityList:reloadData()
                self.attrNode:removeAllChildrenWithCleanup(true)
                local attr = dormitoryVoApi:getAllAttr(self.curStyle,self.curQuality)
                local posTb = #attr == 1 and {
                    ccp(280,90)
                } or {
                    ccp(160,90),
                    ccp(420,90)
                }
                for k,v in pairs(attr) do
                    local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
                    nameStr:setPosition(posTb[k].x,posTb[k].y)
                    self.attrNode:addChild(nameStr)
                    valueStr:setPosition(posTb[k].x+nameStr:getContentSize().width*0.7,posTb[k].y)
                    self.attrNode:addChild(valueStr)
                end
            end
            local bgPic = "dormitory_q"..(idx+1)..".png"
            local curHave = dormitoryVoApi:getLightedNum(self.curStyle,idx+1)
            
            local total = dormitoryVoApi:getBookMaxNum(self.curStyle,idx+1)
            local qualityBtn,menu,numLb = G_addBtn(cell,self.layerNum,ccp(50,60),curHave.."/"..total,bgPic,bgPic,qualityCb,{anchorCcp=ccp(0.5,0.5),childNum=1})
            if idx+1 ~= self.curQuality then
                menu:setColor(ccc3(135,135,135))
            end
            if curHave >= total then
                numLb:setVisible(false)
                G_addSp(cell,ccp(50,60),"dormitory_duigou.png",{anchorCcp=ccp(0.5,0.5)})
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
    local hd2 = LuaEventHandler:createHandler(cb2)
    self.qualityList = LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(640,120),nil)
    self.qualityList:setAnchorPoint(ccp(0,0))
    self.qualityList:setPosition(70,self.bgSize.height-330)
    self.bookNode:addChild(self.qualityList,2)

    self.curList = dormitoryVoApi:getScreenedFurnForBook(0,self.curQuality,self.curStyle)

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callfun2 = function(isMoved)
        self.isMoved=isMoved
    end

    local lenFunc = function()
        return math.ceil(dormitoryVoApi:getBookMaxNum(self.curStyle,self.curQuality)/5)
    end

    G_addScale9Sp(self.bookNode,ccp(10,170),"dormitory_blackBg.png",CCRect(0,0,0,0),CCSizeMake(620,250),{anchorCcp=ccp(0,0),childNum=1})

    self.tv = G_addTv(self.bookNode,ccp(20,180),self.layerNum,CCSizeMake(600,230),callfun,callfun2,110,2,{anchorCcp=ccp(0,0),getLenFun=lenFunc,childNum=1})

    G_addWrapLb(self.bookNode,ccp(320,150),getlocal("dormitory_getAllAttr"),G_getLS(22,18),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    local attr = dormitoryVoApi:getAllAttr(self.curStyle,self.curQuality)    
    local posTb = #attr == 1 and {
        ccp(280,90)
    } or {
        ccp(160,90),
        ccp(420,90)
    }
    for k,v in pairs(attr) do
        local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
        nameStr:setPosition(posTb[k].x,posTb[k].y)
        self.attrNode:addChild(nameStr)
        valueStr:setPosition(posTb[k].x+nameStr:getContentSize().width*0.7,posTb[k].y)
        self.attrNode:addChild(valueStr)
        -- local attrType = G_addLb(self.attrNode,posTb[k],getlocal(v[4]),20,{anchorCcp=ccp(0,0.5)})
        -- G_addLb(self.attrNode,ccp(posTb[k].x+attrType:getContentSize().width,posTb[k].y),"+"..v[2],20,{anchorCcp=ccp(0,0.5),fColor=G_ColorGreenNew})
    end
end

function dormitoryBookDialog:tvHandler(cell,idx,cellH)
    for i=1,5,1 do
        local index = idx*5+i
        if self.curList[index] == nil then
            break
        end
        local cfg = dormitoryVoApi:getFurnCfgById(self.curList[index].furnitureID)
        local vo = dormitoryVoApi:getAnyVoForBookDetail(self.curList[index].furnitureID)
        local cb = function()

            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local height = 420
                -- if cfg.quality == 6 then
                --     height = 780
                -- end
                dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,height),self.acDialog,self.curList[index].furnitureID,1)
                -- self:close()
            end
        end
        local pic = dormitoryVoApi:getFurnInBook(self.curList[index].furnitureID,cb)
        pic:setScale(0.8)
        pic:setPosition(120*i-60,55)
        pic:setAnchorPoint(ccp(0.5,0.5))
        pic:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(pic)
        if dormitoryVoApi:haveFurn(self.curList[index].furnitureID) == true then
            G_addSp(cell,ccp(120*i-50,45),"dormitory_duigou.png",{anchorCcp=ccp(0.5,0.5)})
        end
    end
end

function dormitoryBookDialog:initSet()
    G_addScale9Sp(self.setNode,ccp(320,320),"dormitory_blackBg.png",CCRect(1,1,1,1),CCSizeMake(600,410),{anchorCcp=ccp(0.5,0.5),childNum=0})
    G_addSp(self.setNode,ccp(320,500),"dormitory_titleBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.setNode,ccp(320,500),getlocal("dormitory_setEffect"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local callfun = function(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end

    local callfun2 = function(isMoved)
        self.isMoved=true
    end
    
    self.tv2 = G_addTv(self.setNode,ccp(10,130),self.layerNum,CCSizeMake(620,350),callfun,callfun2,120,3,{anchorCcp=ccp(0,0)})

    G_addWrapLb(self.setNode,ccp(320,80),getlocal("dormitory_setEffDesc"),G_getLS(22,18),450,{anchorCcp=ccp(0.5,0.5),lbType="center"})
end

function dormitoryBookDialog:tvHandler2(cell,idx,cellH)
    G_addSp(cell,ccp(150,50),"iconBg_blue.png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
    G_addSp(cell,ccp(150,50),"dormitory_style"..self.curStyle..".png",{anchorCcp=ccp(0.5,0.5),scale=0.8})
    local needNums = dormitoryVoApi:getSetNeedNum()
    G_addLb(cell,ccp(170,30),"x"..needNums[idx+1],18,{anchorCcp=ccp(0.5,0.5)})
    local effect = dormitoryVoApi:getSetEffect(self.curStyle,needNums[idx+1])
    local attrType
    local numList = {}
    for k,v in pairs(effect) do
        if v.attr then
            for k1,v1 in pairs(v.attr) do
                attrType = k1
                table.insert(numList,v1)
            end
        elseif v.skillD then
            attrType = v.skillD
            local lv = v.sLevel
            local skill = dormitoryVoApi:getSkill(v.skillD)
            for kk,vv in pairs(skill.attr1) do
                if type(vv) == "table" then
                    table.insert(numList,vv[lv])
                end
            end
        end
    end
    local nums = ""
    local str = ""
    
    local colList = {G_PropertyColor20,G_PropertyColor21,G_PropertyColor22}
    local curX = 210
    if attrType == "s1" or attrType == "s2" or attrType == "s3" then
        for k,v in pairs(numList) do
            local num = v
            if attrType == "s2" or attrType == "s3" then
                num = (v*100).."%"
            end
            local numLb = G_addLb(cell,ccp(curX,30),num,20,{anchorCcp=ccp(0,1),fColor=colList[k]})
            curX = curX+numLb:getContentSize().width
            if k < #numList then
                local xg = G_addLb(cell,ccp(curX,30),"/",20,{anchorCcp=ccp(0,1)})
                curX = curX+xg:getContentSize().width
            end
        end
        str = getlocal("dormitory_skillDesc_"..RemoveFirstChar(attrType),{dormitoryVoApi:getSkill(attrType).attr1.value2 and (dormitoryVoApi:getSkill(attrType).attr1.value2*100).."%%" or ""})
    else
        for k,v in pairs(numList) do
            local num = G_getPropertyValueStr(attrType,v)
            local numLb = G_addLb(cell,ccp(curX,60),num,20,{anchorCcp=ccp(0,1),fColor=colList[k]})
            curX = curX+numLb:getContentSize().width
            if k < #numList then
                local xg = G_addLb(cell,ccp(curX,60),"/",20,{anchorCcp=ccp(0,1)})
                curX = curX+xg:getContentSize().width
            end
        end
        str = getlocal("dormitory_attrUpStr",{getlocal("superEquip_attUp_"..attrType)})
        -- str = G_getLS(getlocal("local_war_belongTo")..getlocal("fleetInfoTitle2")..getlocal("superEquip_attUp_"..attrType)..getlocal("peakArena_upgradeBuff"),getlocal("local_war_belongTo").." "..getlocal("fleetInfoTitle2").." "..getlocal("superEquip_attUp_"..attrType).." "..getlocal("peakArena_upgradeBuff"))
    end
    local effLb = G_addWrapLb(cell,ccp(210,45),str,G_getLS(18,16),400,{anchorCcp=ccp(0,0)})
    if attrType == "s1" or attrType == "s2" or attrType == "s3" then
        effLb:setPosition(210,20+effLb:getContentSize().height/2)
    else
        effLb:setPosition(210,50+effLb:getContentSize().height/2)
    end
    G_addSp(cell,ccp(300,0),"dormitory_line.png",{anchorCcp=ccp(0.5,0.5)})
end