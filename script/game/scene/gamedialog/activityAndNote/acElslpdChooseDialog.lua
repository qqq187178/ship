acElslpdChooseDialog = smallDialog:new()

function acElslpdChooseDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acElslpdChooseDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_elslpd_xzmb"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    self.choosed = vo.choose

    local tvY = 100
    local tvH = self.dialogSize.height-63-tvY

    G_addScale9Sp(self.bgLayer,ccp(5,tvY-10),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(530, tvH+20),{anchorCcp=ccp(0,0)})

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved        
    end
    self.tv=G_addTv(self.bgLayer,ccp(15,tvY),self.layerNum,CCSizeMake(510, tvH),callfun,callfun2,210,math.ceil(#cfg.choiceList/3),{anchorCcp=ccp(0,0),noBound=true})

    local callfunc = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.elslpd then
                acElslpdVoApi:updateData(sData.data.elslpd)
                self.acDialog:updateUI()
                self.tv:reloadData()
                -- self:close()
            end
        end
        if self.choosed > 0 then
            socketHelper:elslpd_choose(self.choosed,cb)
        else
            G_showTipsDialog(getlocal("task_tab3_fb_lab9"))
        end
    end

    G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",callfunc,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end

function acElslpdChooseDialog:tvHandler(cell,idx,cellH)
    local vo = acElslpdVoApi:getAcVo()
    local cfg = acElslpdVoApi:getCfg()
    for i=1,3,1 do
        local index = idx*3+i
        local data = cfg.choiceList[index]
        if data == nil then
            do return end
        end
        local hero = FormatItem(data.r)[1]
        local cb0 = function()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.choosed = index
                self.tv:reloadData()
            end
        end

        local icon = heroVoApi:getHeroIcon2(hero.key,1,cell,nil,nil,nil,nil,cb0,self.layerNum)
        icon:setPosition(170*i-85,110)
        icon:setScale(0.9)

        if index == self.choosed then
            local light = G_addSp(cell,ccp(170*i-85, icon:getPositionY()),"ac_elslpd_chooseLight.png",{anchorCcp=ccp(0.5,0.5)})
            local fade1 = CCFadeTo:create(0.5,0)
            local fade2 = CCFadeTo:create(0.5,255)
            local seq = CCSequence:createWithTwoActions(fade1,fade2)
            local rep = CCRepeatForever:create(seq)
            light:runAction(rep)
        end
        local cb1 = function()
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"
            local td = acHuoxianmingjiangHeroInfoDialog:new("h"..hero.id, 1)
            local dialog = td:init("PanelHeaderPopup.png",self.layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(600,800),getlocal("report_hero_message"))
            sceneGame:addChild(dialog, self.layerNum + 1)
        end

        G_addBtn(cell,self.layerNum,ccp(170*i-50,125),"","ac_elslpd_fdj.png","ac_elslpd_fdj.png",cb1,{anchorCcp=ccp(0.5,0.5)})

        -- G_addSp(cell,ccp(170*i-35,15),"ac_elslpd_check.png",{anchorCcp=ccp(0.5,0.5),callFun=cb0,touchNum=2})
        -- G_addBtn(cell,self.layerNum,ccp(170*i-35,15),"","ac_elslpd_check.png","ac_elslpd_check.png",cb0,{anchorCcp=ccp(0.5,0.5)})
        if index == vo.choose then
            G_addSp(cell,ccp(170*i-35, cellH),"newUI_check1_2.png",{anchorCcp=ccp(0.5, 1)})
        end
    end
end