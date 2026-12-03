acJjsjsRewardDialog = smallDialog:new()

function acJjsjsRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acJjsjsRewardDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("super_weapon_challenge_reward_preview"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved 
    end

    self.reward1 = FormatItem(cfg.bp1,nil,true)
    self.reward2 = FormatItem(cfg.ep1,nil,true)
    self.reward3 = FormatItem(cfg.sp1,nil,true)
    self.title1Line = 0
    self.title2Line = math.ceil(#self.reward1/2) + 1
    self.title3Line = math.ceil(#self.reward1/2) + 1 + math.ceil(#self.reward2/2) + 1
    print(self.title1Line)
    print(self.title2Line)
    print(self.title3Line)
    print(math.ceil(#self.reward1/2))
    print(math.ceil(#self.reward2/2))
    print(math.ceil(#self.reward3/2))

    local getH = function(idx)
        if idx == self.title1Line or idx == self.title2Line or idx == self.title3Line then
            return 40
        else
            return 120
        end
    end
    
    -- G_addScale9Sp(self.bgLayer,ccp(270,70),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(524,510),{anchorCcp=ccp(0.5,0),childNum=0})

    self.tv = G_addTv(self.bgLayer,ccp(8,70),self.layerNum,CCSizeMake(524,510),callfun,callfun2,120,math.ceil(#self.reward1/2) + math.ceil(#self.reward2/2) + math.ceil(#self.reward3/2) + 3,{anchorCcp=ccp(0,0),childNum=1,getCellHFun=getH})

    G_addBtn(self.bgLayer,self.layerNum,ccp(270,40),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",nilFunc,{anchorCcp=ccp(0.5,0.5)})
    
    return self.dialogLayer
end

function acJjsjsRewardDialog:tvHandler(cell,idx,cellH)
    if idx == self.title1Line then
        G_addScale9Sp(cell,ccp(0,0),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(524,cellH-10),{anchorCcp=ccp(0,0),childNum=0})
        G_addSp(cell,ccp(262,cellH-10),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
        G_addLb(cell,ccp(262,cellH-10),getlocal("ac_jjsjs_bp1"),20,{anchorCcp=ccp(0.5,1)})
    elseif idx >self.title1Line and idx < self.title2Line then
        G_addScale9Sp(cell,ccp(0,0),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(524,cellH),{anchorCcp=ccp(0,0),childNum=0})
        for i=1,2,1 do
            local index = (idx - self.title1Line - 1)*2+i
            if self.reward1[index] then
                local clickFun = function()
                    if self.reward1[index].type == "dmt" and string.sub(self.reward1[index].key,1,1) == "d" then
                        dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,420),self,self.reward1[index].key,1,nil,nil)
                    else
                        propInfoDialog:create(sceneGame,self.reward1[index],self.layerNum+1)
                    end
                end
                G_addItem(cell,self.layerNum,ccp(240*i-158,60),80,self.reward1[index],{anchorCcp=ccp(0.5,0.5),callFun=clickFun,touchNum=2,isShowTip=false})
                G_addWrapLb(cell,ccp(240*i-98,100),self.reward1[index].name,18,120,{anchorCcp=ccp(0,1)})
                G_addLb(cell,ccp(240*i-125,30),"x"..self.reward1[index].num,18,{anchorCcp=ccp(1,0.5)})
            end
        end
    elseif idx == self.title2Line then
        G_addScale9Sp(cell,ccp(0,0),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(524,cellH-10),{anchorCcp=ccp(0,0),childNum=0})
        G_addSp(cell,ccp(262,cellH-10),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
        G_addLb(cell,ccp(262,cellH-10),getlocal("ac_jjsjs_ep1"),20,{anchorCcp=ccp(0.5,1)})
    elseif idx >self.title2Line and idx < self.title3Line then
        G_addScale9Sp(cell,ccp(0,0),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(524,cellH),{anchorCcp=ccp(0,0),childNum=0})
        for i=1,2,1 do
            local index = (idx - self.title2Line - 1)*2+i
            if self.reward2[index] then
                local clickFun = function()
                    if self.reward2[index].type == "dmt" and string.sub(self.reward2[index].key,1,1) == "d" then
                        dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,420),self,self.reward2[index].key,1,nil,nil)
                    else
                        propInfoDialog:create(sceneGame,self.reward2[index],self.layerNum+1)
                    end
                end
                G_addItem(cell,self.layerNum,ccp(240*i-158,60),80,self.reward2[index],{anchorCcp=ccp(0.5,0.5),callFun=clickFun,touchNum=2,isShowTip=false})
                G_addWrapLb(cell,ccp(240*i-98,100),self.reward2[index].name,18,120,{anchorCcp=ccp(0,1)})
                G_addLb(cell,ccp(240*i-125,30),"x"..self.reward2[index].num,18,{anchorCcp=ccp(1,0.5)})
            end
        end
    elseif idx == self.title3Line then
        G_addScale9Sp(cell,ccp(0,0),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(524,cellH-10),{anchorCcp=ccp(0,0),childNum=0})
        G_addSp(cell,ccp(262,cellH-10),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
        G_addLb(cell,ccp(262,cellH-10),getlocal("ac_jjsjs_sp1"),20,{anchorCcp=ccp(0.5,1)})
    else
        G_addScale9Sp(cell,ccp(0,0),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(524,cellH),{anchorCcp=ccp(0,0),childNum=0})
        for i=1,2,1 do
            local index = (idx - self.title3Line - 1)*2+i
            if self.reward3[index] then
                local clickFun = function()
                    if self.reward3[index].type == "dmt" and string.sub(self.reward3[index].key,1,1) == "d" then
                        dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,420),self,self.reward3[index].key,1,nil,nil)
                    else
                        propInfoDialog:create(sceneGame,self.reward3[index],self.layerNum+1)
                    end
                end
                G_addItem(cell,self.layerNum,ccp(240*i-158,60),80,self.reward3[index],{anchorCcp=ccp(0.5,0.5),callFun=clickFun,touchNum=2,isShowTip=false})
                G_addWrapLb(cell,ccp(240*i-98,100),self.reward3[index].name,18,120,{anchorCcp=ccp(0,1)})
                G_addLb(cell,ccp(240*i-125,30),"x"..self.reward3[index].num,18,{anchorCcp=ccp(1,0.5)})
            end
        end
    end
    
end