dormitoryStyleDialog = smallDialog:new()

function dormitoryStyleDialog:new(style)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.room = style

    return nc
end

function dormitoryStyleDialog:init(layerNum,dialogSize,acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_style"..self.room.."_name"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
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

    self.styleList = {}
    local styles = dormitoryVoApi:getStyleInRoom(self.room)
    for k,v in pairs(styles) do
        self.styleList[k] = v
    end
    G_dayin(self.styleList)
    local nothing = true
    for k,v in pairs(self.styleList) do
        if v ~= nil then
            nothing = false
            break
        end
    end
    if nothing then
        G_addWrapLb(self.bgLayer,ccp(270,300),getlocal("dormitory_wrhfg"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    end

    local callFunc = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callFun2 = function(isMoved)
        self.isMoved = isMoved
    end

    local getLen = function()
        return 3
    end

    local getCellH = function(idx)
        if not self.styleList[idx+1] then
            return 0
        else
            return 410
        end
    end

    self.tv = G_addTv(self.bgLayer,ccp(8,60),self.layerNum,CCSizeMake(524,self.bgSize.height-130),callFunc,callFun2,350,1,{anchorCcp=ccp(0,0),getLenFun=getLen,getCellHFun=getCellH})

    G_addWrapLb(self.bgLayer,ccp(270,30),getlocal("dormitory_style_desc"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    return self.dialogLayer
end

function dormitoryStyleDialog:tvHandler(cell,idx,cellH)
    if not self.styleList[idx+1] then
        do return end
    end
    G_addScale9Sp(cell,ccp(0,5),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,cellH-40),{anchorCcp=ccp(0,0),childNum=0})
   
    local needNum = dormitoryVoApi:getSetNeedNum()
    local needQuality = dormitoryVoApi:getSetNeedQuality()

    local initY = 330
    for k,v in pairs(needNum) do
        local effect = dormitoryVoApi:getSetEffect(idx+1,needNum[k])
        local attrType
        local numList = {}
        for k1,v1 in pairs(effect) do
            if v1.attr then
                for k2,v2 in pairs(v1.attr) do
                    attrType = k2
                    table.insert(numList,v2)
                end
            elseif v1.skillD then
                attrType = v1.skillD
                local lv = v1.sLevel
                local skill = dormitoryVoApi:getSkill(v1.skillD)
                for kk,vv in pairs(skill.attr1) do
                    if type(vv) == "table" then
                        table.insert(numList,vv[lv])
                    end
                end
            end
        end
        local nums = ""
        
        local str
    
        local colList = {G_PropertyColor20,G_PropertyColor21,G_PropertyColor22}
        local curX = 150
        if attrType == "s1" or attrType == "s2" or attrType == "s3" then
            for k1,v1 in pairs(numList) do
                local num = v1
                if attrType == "s2" or attrType == "s3" then
                    num = (v1*100).."%"
                end
                local numLb = G_addLb(cell,ccp(curX,initY-30),num,20,{anchorCcp=ccp(0,1),fColor=colList[k1]})
                if self.styleList[idx+1][needQuality-1+k1] >= v then
                    if needQuality-1+k1 >= 6 then
                        print("添加下划线"..needQuality-1+k1)
                        G_labelAddUnderLine(numLb,nil,colList[k1])
                    else
                        if self.styleList[idx+1][needQuality+k1] < v then
                            print("添加下划线"..needQuality-1+k1)
                            G_labelAddUnderLine(numLb,nil,colList[k1])
                        end
                    end
                end
                curX = curX+numLb:getContentSize().width
                if k1 < #numList then
                    local xg = G_addLb(cell,ccp(curX,initY-30),"/",20,{anchorCcp=ccp(0,1)})
                    curX = curX+xg:getContentSize().width
                end
            end
            -- print(dormitoryVoApi:getSkill(attrType).value2)
            str = getlocal("dormitory_skillDesc_"..RemoveFirstChar(attrType),{dormitoryVoApi:getSkill(attrType).attr1.value2 and (dormitoryVoApi:getSkill(attrType).attr1.value2*100).."%%" or ""})
        else
            for k1,v1 in pairs(numList) do
                local num = G_getPropertyValueStr(attrType,v1)
                local numLb = G_addLb(cell,ccp(curX,initY+10),num,20,{anchorCcp=ccp(0,1),fColor=colList[k1]})
                if self.styleList[idx+1][needQuality-1+k1] >= v then
                    if needQuality-1+k1 >= 6 then
                        print("添加下划线"..needQuality-1+k1)
                        G_labelAddUnderLine(numLb,nil,colList[k1])
                    else
                        if self.styleList[idx+1][needQuality+k1] < v then
                            print("添加下划线"..needQuality-1+k1)
                            G_labelAddUnderLine(numLb,nil,colList[k1])
                        end
                    end
                end
                curX = curX+numLb:getContentSize().width
                if k1 < #numList then
                    local xg = G_addLb(cell,ccp(curX,initY+10),"/",20,{anchorCcp=ccp(0,1)})
                    curX = curX+xg:getContentSize().width
                end
            end
            str = getlocal("dormitory_attrUpStr",{getlocal("superEquip_attUp_"..attrType)})
            -- str = getlocal("local_war_belongTo")..getlocal("fleetInfoTitle2")..getlocal("superEquip_attUp_"..attrType)..getlocal("peakArena_upgradeBuff")
            -- str = G_getLS(getlocal("local_war_belongTo")..getlocal("fleetInfoTitle2")..getlocal("superEquip_attUp_"..attrType)..getlocal("peakArena_upgradeBuff"),getlocal("local_war_belongTo").." "..getlocal("fleetInfoTitle2").." "..getlocal("superEquip_attUp_"..attrType).." "..getlocal("peakArena_upgradeBuff"))
        end
        local effLb = G_addWrapLb(cell,ccp(150,initY-20),str,G_getLS(18,16),350,{anchorCcp=ccp(0,0.5)})
        effLb:setPositionY(initY-30+effLb:getContentSize().height/2)
        if attrType == "s1" or attrType == "s2" or attrType == "s3" then
            effLb:setPositionY(initY-30+effLb:getContentSize().height/2)
        else
            effLb:setPositionY(initY+10+effLb:getContentSize().height/2)
        end

        -- G_addSp(cell,ccp(70,initY),"iconBg_blue.png",{anchorCcp=ccp(0.5,0.5),scale=0.7})
        if self.styleList[idx+1][needQuality] >= v then
            local styleSp = G_addSp(cell,ccp(70,initY),"dormitory_style"..(idx+1)..".png",{anchorCcp=ccp(0.5,0.5),childNum=1,isGray=false,scale=0.7})
            G_addLb(cell,ccp(90,initY-24),"x"..v,18,{anchorCcp=ccp(0.5,0.5),childNum=2})
            -- G_addSp(cell,ccp(70,initY),"dormitory_duigou.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
        else
            local styleSp = G_addSp(cell,ccp(70,initY),"dormitory_style"..(idx+1)..".png",{anchorCcp=ccp(0.5,0.5),childNum=1,isGray=true,scale=0.7})
            G_addLb(cell,ccp(90,initY-24),"x"..v,18,{anchorCcp=ccp(0.5,0.5),childNum=2})
            effLb:setColor(ccc3(143,143,143))
        end
        G_addSp(cell,ccp(270,initY-60),"dormitory_line.png",{anchorCcp=ccp(0.5,0.5)})
        initY = initY - 120
    end 
    
    local curNum = self.styleList[idx+1][1]
    G_addSp(cell,ccp(262,390),"dormitory_titleBg2.png",{anchorCcp=ccp(0.5,0.5),childNum=0})
    G_addWrapLb(cell,ccp(262,390),getlocal("dormitory_style"..self.room.."_num",{getlocal("dormitory_style"..(idx+1)),curNum}),G_getLS(20,16),450,{anchorCcp=ccp(0.5,0.5),lbType="center",childNum=1})
    
end