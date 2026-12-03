acJjsjsChooseDialog = smallDialog:new()

function acJjsjsChooseDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acJjsjsChooseDialog:init(layerNum, dialogSize, acDialog)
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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_jjsjs_xzmb"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)
    G_addSp(self.bgLayer,ccp(0,self.bgSize.height-50),"newUI_bkg10.png",{anchorCcp=ccp(0,1),childNum=0})

    G_addWrapLb(self.bgLayer,ccp(270,590),getlocal("ac_jjsjs_choose_desc"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=ccc3(227,139,105)})

    self.selected = vo.choose
    self.select = self.selected

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end

    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end

    self.reward = FormatItem(cfg.bp1,nil,true)
    self.tv = G_addTv(self.bgLayer,ccp(15,150),self.layerNum,CCSizeMake(510,400),callfun,callfun2,180,math.ceil(#self.reward/3),{anchorCcp=ccp(0,0),touchNum=4})
    local nilf = function()
        do return end
    end
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilf);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-5)
    local rect=CCSizeMake(self.bgSize.width,600)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(2)
    touchDialogBg1:setPosition(ccp(0,550))
    touchDialogBg1:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg1,6);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilf);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-5)
    local rect=CCSizeMake(self.bgSize.width,150)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(2)
    touchDialogBg2:setPosition(ccp(0,0))
    touchDialogBg2:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg2,6);
    local select = function()
        if self.select == 0 then
            G_showTipsDialog(getlocal("ac_jjsjs_swxzmb"))
            do return end
        end

        local sendSelect = function()
            local cb = function(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret == true and sData.data.jjsjs then
                    acJjsjsVoApi:updateData(sData.data.jjsjs)
                    self.acDialog:refreshBaodi()
                    self:close()
                end
            end
            socketHelper:jjsjs_select(self.select,cb)
        end

        if self.select ~= self.selected then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sendSelect,getlocal("dialog_title_prompt"),getlocal("ac_jjsjs_qrghmb"),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
        else
            self:close()
            -- G_showTipsDialog(getlocal("ac_jjsjs_select_same"))
        end
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,60),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",select,{anchorCcp=ccp(0.5,0.5),childNum=7,touchNum=7})

    G_addWrapLb(self.bgLayer,ccp(270,120),getlocal("ac_jjsjs_select_ck"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    return self.dialogLayer
end

function acJjsjsChooseDialog:tvHandler(cell,idx,cellH)
    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()
    for i=1,3,1 do
        local index = idx*3+i
        if self.reward[index] then
            local bg = "acJjsjs_targetBg.png"
            if index == self.select then
                bg = "acJjsjs_targetBg1.png"
            end
            local choosefun = function()
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    self.select = index
                    print(self.select)
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            end
            -- G_addSp(cell,ccp(170*i-85,90),bg,{anchorCcp=ccp(0.5,0.5),callFun=choosefun,touchNum=4})
            G_addBtn(cell,self.layerNum,ccp(170*i-85,90),"",bg,bg,choosefun,{anchorCcp=ccp(0.5,0.5),touchNum=2})
            local clickFun = function()
                print(self.tv:getScrollEnable())
                print(self.tv:getIsScrolled())
                if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    -- print(G_checkClickEnable())
                    -- if G_checkClickEnable()==false then
                    --     do return end
                    -- else
                    --     base.setWaitTime=G_getCurDeviceMillTime()
                    -- end
                    PlayEffect(audioCfg.mouseClick)
                    self.select = index
                    if self.reward[index].type == "dmt" and string.sub(self.reward[index].key,1,1) == "d" then
                        dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,420),self,self.reward[index].key,1,nil,nil)
                    else
                        propInfoDialog:create(sceneGame,self.reward[index],self.layerNum+1)
                    end
                    print(self.select)
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            end
            G_addItem(cell,self.layerNum,ccp(170*i-85,110),100,self.reward[index],{anchorCcp=ccp(0.5,0.5),isShowNum=true,callFun=clickFun,touchNum=3,isShowTip=false})
            -- G_addLb(cell,ccp(170*i-85,50),getlocal("ac_jjsjs_select_gl1",{cfg.rateShow[index].rate0*100}),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(75,75,75)})
            G_addWrapLb(cell,ccp(170*i-85,3),getlocal("ac_jjsjs_select_gl2",{cfg.rateShow[index].rate1*100}),20,150,{anchorCcp=ccp(0.5,0),lbType="center"})
        end
    end
end