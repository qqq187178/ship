acXrdzQuizDialog = smallDialog:new()

function acXrdzQuizDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acXrdzQuizDialog:init(layerNum, dialogSize, acDialog)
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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_xrdz_quiz_title"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    local randNum = math.ceil(math.random(1,#cfg.questionData))
    local data = cfg.questionData[randNum]

    G_addWrapLb(self.bgLayer,ccp(270,400),getlocal(data.question),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    self.selected = 0
    self.checkedList = {}

    local posTb = {ccp(50,350),ccp(50,300),ccp(50,250)}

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
    posTb = shuffle(posTb)

    for i=1,3,1 do
        local select = function()
            self.selected = i
            for k,v in pairs(self.checkedList) do
                if k == i then
                    v:setVisible(true)
                else
                    v:setVisible(false)
                end
            end
        end
        G_addBtn(self.bgLayer,self.layerNum,posTb[i],"","ac_xrdz_check.png","ac_xrdz_check.png",select,{anchorCcp=ccp(0.5,0.5)})
        self.checkedList[i] = G_addSp(self.bgLayer,posTb[i],"ac_xrdz_checked.png",{anchorCcp=ccp(0.5,0.5)})
        self.checkedList[i]:setVisible(false)
        G_addWrapLb(self.bgLayer,ccp(100,posTb[i].y),getlocal(data["answer"..i]),G_getLS(20,16),400,{anchorCcp=ccp(0,0.5)})
    end

    local confirm = function()
        if self.selected ~= data.answer then
            G_showTipsDialog(getlocal("ac_xrdz_wrong"))
        else
            self.acDialog:showDice()
            self:close()
        end
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,60),getlocal("confirm"),"newUI_btn4.png","newUI_btn4.png",confirm,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end