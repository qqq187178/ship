dormitoryRoomDialog = smallDialog:new()

function dormitoryRoomDialog:new(idx,isMine,num)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.idx = idx
    self.isMine = isMine
    self.num = num

    return nc
end

function dormitoryRoomDialog:init(layerNum,dialogSize,acDialog)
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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_room"..self.num),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-23)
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

    self.state = self.acDialog.roomState["r"..self.idx]

    self.furnLayer = CCLayer:create()
    self.furnLayer:setPosition(0,0)
    self.bgLayer:addChild(self.furnLayer)

    self.furnNode = CCNode:create()
    self.furnNode:setPosition(0,0)
    self.furnLayer:addChild(self.furnNode)

    self.furnLayer:registerScriptTouchHandler(function (fn,x,y,touch)

        if fn=="began" then
            self.initX = x
            print(self.initX)
            return 1
        elseif fn == "moved" then
            local targetX = self.furnNode:getPositionX()+(x-self.initX)
            if y < 570 or y > 880 or targetX < -280 or targetX > 0 then
                do return end
            end
            self.furnNode:setPositionX(targetX)
        elseif fn=="ended" then
        end
    end,false,-(self.layerNum-1)*20-3,false)

    self.furnLayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.furnLayer:setTouchEnabled(true)
    dormitoryVoApi:addRoomAnim(self.bgLayer,self.idx,1,406)

    G_addSp(self.bgLayer,ccp(320,self.bgSize.height-62),"dormitory_titleBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.mgdLb = G_addLb(self.bgLayer,ccp(320,self.bgSize.height-62),getlocal("dormitory_mgd",{dormitoryVoApi:getRoomMgd(self.idx)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local cur = 0
    local max = dormitoryVoApi:posNum(self.idx,self.state.quality)
    for k,v in pairs(self.state.furniture) do
        if v ~= 0 then
            cur = cur+1
        end
    end
    self.furnNumLb = G_addWrapLb(self.bgLayer,ccp(420,50),getlocal("dormitory_furnmax",{cur.."/"..max}),20,120,{anchorCcp=ccp(0,0.5)})

    self:showFurn()
    
    self.buffNode = CCNode:create()
    self.buffNode:setPosition(0,0)
    self.bgLayer:addChild(self.buffNode)

    self:showBuff()

    if self.isMine == false then
        if self.buffNode then
            self.buffNode:setVisible(false)
        end
        if self.lvUpArrow then
            self.lvUpArrow:setVisible(false)
        end
        if self.sjBtn then
            self.sjBtn:setVisible(false)
        end
    end

    return self.dialogLayer
end

function dormitoryRoomDialog:showFurn()
    local posTb = {
        ccp(451,300-56),
        ccp(423,300-243),
        ccp(544,300-254),
        ccp(346,300-245),
        ccp(835,300-182),
        ccp(636,300-79),
        ccp(220,300-241),
        ccp(698,300-213),
        ccp(62,300-211),
        ccp(225,300-103),
    }
    if self.idx == 4 or self.idx == 6 then
        posTb = {
            ccp(398,300-56),
            ccp(423,300-243),
            ccp(669,300-254),
            ccp(346,300-245),
            ccp(529,300-182),
            ccp(792,300-79),
            ccp(220,300-241),
            ccp(822,300-213),
            ccp(62,300-211),
            ccp(193,300-103),
        }
    end
    local sizeTb = {
        CCSizeMake(137,101),
        CCSizeMake(84,102),
        CCSizeMake(150,80),
        CCSizeMake(62,97),
        CCSizeMake(123,225),
        CCSizeMake(91,96),
        CCSizeMake(182,106),
        CCSizeMake(150,162),
        CCSizeMake(124,156),
        CCSizeMake(137,160),
    }

    self.furnNode:removeAllChildrenWithCleanup(true)

    self.furnBg = G_addSp(self.furnNode,ccp(0,400),"dormitory_roomDi"..self.idx..".png",{anchorCcp=ccp(0,0)})
    -- self.furnBg = G_addSp_noPlist(self.furnNode,"public/dormitory/dormitory_roomDi"..self.idx..".png",ccp(0,400),{anchorCcp=ccp(0,0)})
    
    local cur = 0
    local max = dormitoryVoApi:posNum(self.idx,self.state.quality)
    for k,v in pairs(self.state.furniture) do
        if v ~= 0 then
            cur = cur+1
        end
    end
    self.furnNumLb:setString(getlocal("dormitory_furnmax",{cur.."/"..max}))

    for k,v in pairs(posTb) do
        local callback = function()
            if self.isMine == false then
                do return end
            end
            if dormitoryVoApi:posIsUnlock(k,self.state.quality,self.idx) then
                G_dayin(self.state.furniture)
                if self.state.furniture[k] == 0 then
                    if dormitoryVoApi:checkFreePos(k,self.idx) then
                        dormitoryVoApi:showSelectFurn(self.layerNum+1,CCSizeMake(640,700),self,k,"r"..self.idx,k)
                    else
                        G_showTipsDialog(getlocal("dormitory_qfzzgdwz"))
                    end
                else
                    local height = 420
                    local vo = dormitoryVoApi:getFurnVoById(self.state.furniture[k])
                    
                    local cfg = dormitoryVoApi:getFurnCfgById(vo.FID)
                    if cfg.quality == 6 then
                        height = 780
                    end
                    dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,height),self,self.state.furniture[k],4,"r"..self.idx,k)
                end
            else
                G_showTipsDialog(getlocal("dormitory_gwzwjs"))
            end

        end
        local bgStr = "dormitory_furnBg1.png"
        if dormitoryVoApi:posIsFixed(k,self.idx) == false then
            bgStr = "dormitory_furnBg2_1.png"
        end
        local addBg = G_addScale9Sp(self.furnBg,v,bgStr,CCRect(30,30,1,1),sizeTb[k],{anchorCcp=ccp(0.5,0.5),callFun=callback,childNum=1})
        addBg:setTouchPriority(-(self.layerNum-1)*20-2)
        if self.state.furniture[k] ~= 0 then
            local furn
            if self.isMine then
                furn = dormitoryVoApi:getFurnInRoom(self.state.furniture[k],sizeTb[k],not dormitoryVoApi:posIsFixed(k,self.idx))
            else
                furn = dormitoryVoApi:getFurnInRoom2(self.state.furniture[k],sizeTb[k],not dormitoryVoApi:posIsFixed(k,self.idx))
            end
            if furn ~= nil then
                furn:setPosition(v.x,v.y)
                furn:setAnchorPoint(ccp(0.5,0.5))
                self.furnBg:addChild(furn,2)
            else
                if dormitoryVoApi:posIsUnlock(k,self.state.quality,self.idx) then
                    G_addSp(self.furnBg,v,"dormitory_add.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
                else
                    G_addSp(self.furnBg,v,"dormitory_lock.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
                end
            end
        else
            if dormitoryVoApi:posIsUnlock(k,self.state.quality,self.idx) then
                G_addSp(self.furnBg,v,"dormitory_add.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
                G_addLb(self.furnBg,ccp(v.x,v.y-sizeTb[k].height/2+15),getlocal("dormitory_furnType"..k),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
            else
                local puted = 0
                for k,v in pairs(self.state.furniture) do
                    if v ~= 0 then
                        puted = puted + 1
                    end
                end
                if puted == dormitoryVoApi:posMaxNum(self.idx) then
                    addBg:setVisible(false)
                else
                    G_addSp(self.furnBg,v,"dormitory_lock.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
                end
            end
        end
        if dormitoryVoApi:posIsUnlock(k,self.state.quality,self.idx) then
            if dormitoryVoApi:posHasBetter(k,self.idx) then
                G_addSp(self.furnBg,ccp(v.x+15,v.y+15),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
            end
        end
    end
    self.mgdLb:setString(getlocal("dormitory_mgd",{dormitoryVoApi:getRoomMgd(self.idx)}))
    self.acDialog.mgdLb:setString(getlocal("dormitory_zmgd",{dormitoryVoApi:getTotalMgd()}))
end

function dormitoryRoomDialog:showBuff()
    self.buffNode:removeAllChildrenWithCleanup(true)
    G_addScale9Sp(self.buffNode,ccp(320,290),"dormitory_blackBg.png",CCRect(1,1,1,1),CCSizeMake(640,180),{anchorCcp=ccp(0.5,0.5),childNum=0})

    G_addSp(self.buffNode,ccp(320,360),"dormitory_titleBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.buffNode,ccp(320,360),getlocal("dormitory_roomAttr"..dormitoryVoApi:getRoomType(self.idx)),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local posTb1 = {
        ccp(160,320),
        ccp(160,295),
        ccp(160,270),
        ccp(160,245)
    }
    local posTb2 = {
        ccp(400,320),
        ccp(400,295),
        ccp(400,270),
        ccp(400,245)
    }
    if self.state.quality == 6 then
        posTb1 = {
            ccp(280,320),
            ccp(280,295),
            ccp(280,270),
            ccp(280,245)
        }
    end
    local attr1 = dormitoryVoApi:getRoomAttr(self.idx,self.state.quality)
    for k,v in pairs(attr1) do
        local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
        nameStr:setPosition(posTb1[k].x,posTb1[k].y)
        self.buffNode:addChild(nameStr)
        valueStr:setPosition(posTb1[k].x+nameStr:getContentSize().width*0.7,posTb1[k].y)
        self.buffNode:addChild(valueStr)
        -- G_addLb(self.buffNode,posTb1[k],dormitoryVoApi:getAttUpStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    end

    if self.state.quality < 6 then
        local attr2 = dormitoryVoApi:getRoomAttrNext(self.idx,self.state.quality)
        for k,v in pairs(attr2) do
            local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
            nameStr:setPosition(posTb2[k].x,posTb2[k].y)
            self.buffNode:addChild(nameStr)
            valueStr:setPosition(posTb2[k].x+nameStr:getContentSize().width*0.7,posTb2[k].y)
            self.buffNode:addChild(valueStr)
            -- G_addLb(self.buffNode,posTb2[k],dormitoryVoApi:getAttUpStr(v),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
        end
        self.lvUpArrow = G_addSp(self.buffNode,ccp(320,280),"dormitory_jt.png",{anchorCcp=ccp(0.5,0.5)})

        local sjNeed = FormatItem(dormitoryVoApi:getRoomUpNeed(self.idx,self.state.quality))
        local initX = 280
        local initY = 150
        for k,v in pairs(sjNeed) do
            G_addItem(self.buffNode,self.layerNum,ccp(initX,initY),40,v,{anchorCcp=ccp(0.5,0.5),touchNum=3,isHideInfoPanelNum=true,isNoBg=true})
            local have = 0
            if dormitoryVoApi:getPropNum(v.key) then
                have = dormitoryVoApi:getPropNum(v.key)
            end
            local numLb = G_addLb(self.buffNode,ccp(initX+30,initY),FormatNumber(have).."/"..v.num,16,{anchorCcp=ccp(0,0.5)})
            if have < v.num then
                numLb:setColor(G_ColorRed)
            else
                numLb:setColor(G_ColorGreenNew)
            end
            -- initX = initX+8
            initY = initY-40
        end
        if dormitoryVoApi:getRoomUpgradeAddPos(self.idx,self.state.quality) then
            G_addLb(self.buffNode,ccp(320,220),getlocal("dormitory_addPos"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorRed})
        end

        local lvUpCb = function()
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    dormitoryVoApi:onRefreshData(sData.data.dormitory)
                    dormitoryVoApi:addLvUpEffect(self.bgLayer,ccp(320,400))
                    self.state = self.acDialog.roomState["r"..self.idx]
                    self:showBuff()
                    self:showFurn()
                    dormitoryVoApi:resetRooms(self.acDialog.roomNode,self.acDialog.layerNum,self.acDialog)
                end
            end
            socketHelper:dormitory_lvup("r"..self.idx,cb)
        end
        self.sjBtn = G_addBtn(self.buffNode,self.layerNum,ccp(320,60),getlocal("dormitory_sjfj"),"newUI_btn4.png","newUI_btn4.png",lvUpCb,{anchorCcp=ccp(0.5,0.5)})
    end
end