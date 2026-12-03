acXrdzCardDialog = smallDialog:new()

function acXrdzCardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acXrdzCardDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_xrdz_card_title"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    local cardList = {1,1,2,2,3,3}

    local shuffle = function(t)
        if type(t)~="table" then
            return
        end
        local tab={}
        local index=1
        while #t~=0 do
            local n=math.random(0,#t)
            if t[n]~=nil then
                tab[index]=t[n]
                table.remove(t,n)
                index=index+1
            end
        end
        return tab
    end

    cardList = shuffle(cardList)

    local posTb = {
        ccp(90,300),
        ccp(270,300),
        ccp(450,300),
        ccp(90,200),
        ccp(270,200),
        ccp(450,200),
    }

    self.opened = 0
    self.curcard = 0
    self.btnList = {}

    for i=1,6,1 do
        G_addSp(self.bgLayer,posTb[i],"ac_xrdz_card"..cardList[i]..".png",{anchorCcp=ccp(0.5,0.5)})
        local open = function()
            self.btnList[i]:setOpacity(0)
            if self.curcard == 0 then
                self.opened = self.opened + 1
                self.curcard = i
            else
                if cardList[self.curcard] == cardList[i] then
                    self.opened = self.opened + 1
                    self.curcard = 0
                else
                    self.opened = self.opened - 1
                    local fade1 = CCFadeTo:create(1,255)
                    local fade2 = CCFadeTo:create(1,255)
                    self.btnList[self.curcard]:runAction(fade1)
                    self.btnList[i]:runAction(fade2)
                    self.curcard = 0
                end
            end
            if self.opened == 6 then
                print("恭喜通关")
                self.acDialog:showDice()
                self:close()
            end
        end
        self.btnList[i] = G_addBtn(self.bgLayer,self.layerNum,posTb[i],"","ac_xrdz_card.png","ac_xrdz_card.png",open,{anchorCcp=ccp(0.5,0.5)})
    end

    return self.dialogLayer
end