acJlxyRewardDialog = smallDialog:new()

function acJlxyRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acJlxyRewardDialog:init(layerNum, dialogSize, acDialog, reward, changeTb)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    
    local pCfg, pInfo = heroCollegeVoApi:getShopPropCfg()

    self.dialogLayer=CCLayer:create()
    self.bgSize=dialogSize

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
	
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))
    if #reward == 1 then
        local pos = ccp(0,0)
        local item = G_addItem(self.dialogLayer,self.layerNum,pos,100,FormatItem(reward[1])[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        item:setTouchPriority(-(self.layerNum-1)*20-2)
        if changeTb["1"] ~= nil then
            G_addSp(self.dialogLayer,ccp(pos.x-50,pos.y-20),"ac_jlxy_jt.png",{anchorCcp=ccp(0.5,0.5)})
            G_addItem(self.dialogLayer,self.layerNum,ccp(pos.x-40,pos.y-70),30,pInfo,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
            G_addLb(self.dialogLayer,ccp(pos.x,pos.y-70),""..changeTb["1"],18,{anchorCcp=ccp(0,0.5)})
            G_addWrapLb(self.dialogLayer,ccp(0,-300),getlocal("ac_jlxy_zhdj",{changeTb[1]}),G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5)})
        end
    end
    if #reward == 10 then
        local posTb = {
            ccp(-140,140),
            ccp(0,140),
            ccp(140,140),
            ccp(-210,0),
            ccp(-70,0),
            ccp(70,0),
            ccp(210,0),
            ccp(-140,-140),
            ccp(0,-140),
            ccp(140,-140),
        }
        -- local rewards = FormatItem(reward)
        local zhdj = 0
        for i=1,10,1 do
            local pos = posTb[i]
            local item = G_addItem(self.dialogLayer,self.layerNum,pos,100,FormatItem(reward[i])[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
            item:setTouchPriority(-(self.layerNum-1)*20-2)
            if changeTb[""..i] ~= nil then
                G_addSp(self.dialogLayer,ccp(pos.x-50,pos.y-20),"ac_jlxy_jt.png",{anchorCcp=ccp(0.5,0.5)})
                G_addItem(self.dialogLayer,self.layerNum,ccp(pos.x-40,pos.y-70),30,pInfo,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
                G_addLb(self.dialogLayer,ccp(pos.x,pos.y-70),""..changeTb[""..i],18,{anchorCcp=ccp(0,0.5)})
                zhdj = zhdj+changeTb[""..i]
            end
        end
        if zhdj>0 then
            G_addWrapLb(self.dialogLayer,ccp(0,-300),getlocal("ac_jlxy_zhdj",{zhdj}),G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5)})
        end
    end

    return self.dialogLayer
end