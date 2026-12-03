acElslpdRewardDialog = smallDialog:new()

function acElslpdRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc 
end

function acElslpdRewardDialog:init(layerNum, dialogSize, acDialog, reward, state, tag, round1)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    self.reward = reward
    self.state = state
    self.round1 = round1

    local vo = acElslpdVoApi:getAcVo()
    local cfg = acElslpdVoApi:getCfg()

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_elslpd_roulette",{vo.acCfg.times[tag]  +  vo.acCfg.times[#vo.acCfg.times] * (vo.roundNum - 1)}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    -- local needAdd = cfg.drawList[round1 == true and 1 or 2][tag].r.elslpd ~= nil
    -- if needAdd then
    --     if vo.choose ~= 0 then
    --         local chooseItem = FormatItem(cfg.choiceList[vo.choose].r1)[1]
    --         chooseItem.num = cfg.drawList[round1 == true and 1 or 2][tag].r.elslpd[1].p2
    --         table.insert(self.reward,1,chooseItem)
    --     else
    --         local nullItem = {name="null"}
    --         table.insert(self.reward,1,nullItem)
    --     end
    -- end

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved        
    end

    G_addScale9Sp(self.bgLayer,ccp(6,100),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(522,154),{anchorCcp=ccp(0,0)})

    self.tv=G_addTv(self.bgLayer,ccp(30,120),self.layerNum,CCSizeMake(500,120),callfun,callfun2,120,math.ceil(#self.reward/3),{anchorCcp=ccp(0,0),noBound=true})

    if self.state == 1 then
        local function drawFun()
            local function drawCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.elslpd then
                    acElslpdVoApi:updateData(sData.data.elslpd)
                    FormatItem2(sData.data.elslpd.reward, true, true)
                    G_dadian2("ac_elslpd_jindubaoxiang_"..tag,1)
                    self.acDialog:updateUI()
                    self:close()
                end
            end
            socketHelper:elslpd_getDrawReward(tag, drawCallback)
        end
        G_addBtn(self.bgLayer,self.layerNum,ccp(270,55),getlocal("daily_scene_get"),"newUI_btn6.png","newUI_btn6.png",drawFun,{anchorCcp=ccp(0.5,0.5)})
    else
        local function nilFun()
            self:close()
        end
        G_addBtn(self.bgLayer,self.layerNum,ccp(270,55),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",nilFun,{anchorCcp=ccp(0.5,0.5)})
    end

    return self.dialogLayer
end

function acElslpdRewardDialog:tvHandler(cell,idx,cellH)
    local vo = acElslpdVoApi:getAcVo()
    local cfg = acElslpdVoApi:getCfg()
    
    for i=1,3,1 do
        local index = idx*3+i
        if self.reward[index] == nil then
            do return end
        end
        local reward = self.reward[index]
        if reward.name == "null" then
            G_addSp(cell,ccp(155*i-77.5,60),"iconBg_blue.png",{anchorCcp=ccp(0.5,0.5)})
            G_addSp(cell,ccp(155*i-77.5,60),"ac_elslpd_wenhao.png",{anchorCcp=ccp(0.5,0.5)})
        else
            G_addItem(cell,self.layerNum,ccp(155*i-77.5,60),100,reward,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        end

        if self.round1 then
            -- G_addLb(cell,ccp(155*i-37.5,100),"x2",20,{anchorCcp=ccp(0.5,0.5),fColor=G_ColorRed})
            G_addSp(cell,ccp(155*i-41.5,98),"ac_elslpd_x2.png",{anchorCcp=ccp(0.5,0.5)})
        end
    end
end