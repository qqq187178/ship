acJjsjsTq2Dialog = smallDialog:new()

function acJjsjsTq2Dialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acJjsjsTq2Dialog:init(layerNum, dialogSize, acDialog,lqbtn)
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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_jjsjs_tq2Title"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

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

    G_addWrapLb(self.bgLayer,ccp(270,self.bgSize.height-90),getlocal("ac_jjsjs_tq2_select"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=ccc3(227,139,105)})

    self.select = 0
    self.reward = FormatItem(cfg.bp1,nil,true)

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer,ccp(26,100),self.layerNum,CCSizeMake(488,400),callfun,callfun2,135,math.ceil(#self.reward/4),{anchorCcp=ccp(0,0)})

    local lq = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.select == 0 then
            G_showTipsDialog(getlocal("task_tab3_fb_lab9"))
            do return end
        end
        local cb = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret == true and sData.data.jjsjs then
                acJjsjsVoApi:updateData(sData.data.jjsjs)
                if sData.data.jjsjs.reward then
                    FormatItem2(sData.data.jjsjs.reward,true,true)
                end
                self.acDialog.acDialog.tqBtn:setOpacity(255)
                self.acDialog.acDialog.tqLock:setVisible(false)
                self.acDialog.acDialog.tenNeed = 9
                self.acDialog.acDialog:refreshLabel()
                G_addOneEff(self.acDialog.acDialog.bgLayer,ccp(545,G_SH-230),10,"ac_jjsjs_unlockEff",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                self.acDialog:close()
                self:close()
            end 
        end
        socketHelper:jjsjs_unlock(self.select,cb)
    end
    if lqbtn then
        G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),getlocal("ac_zzft_lb_btnSelect"),"newUI_btn5.png","newUI_btn5.png",lq,{anchorCcp=ccp(0.5,0.5)})
    end

    return self.dialogLayer
end

function acJjsjsTq2Dialog:tvHandler(cell,idx,cellH)
    local vo = acJjsjsVoApi:getAcVo()
    local cfg = acJjsjsVoApi:getCfg()
    for i=1,4,1 do
        local index = idx*4+i
        local reward = self.reward[index]
        if not reward then
            do return end
        end
        local clickFun = function()
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                self.select = index
                if self.reward[index].type == "dmt" and string.sub(self.reward[index].key,1,1) == "d" then
                    dormitoryVoApi:showFurnDetail(self.layerNum+1,CCSizeMake(560,420),self,self.reward[index].key,1,nil,nil)
                else
                    propInfoDialog:create(sceneGame,self.reward[index],self.layerNum+1)
                end
                self.tv:reloadData()
                print(self.select)
            end
        end
        G_addItem(cell,self.layerNum,ccp(122*i-61.5,50),100,self.reward[index],{anchorCcp=ccp(0.5,0.5),isShowNum=true,callFun=clickFun,touchNum=2,isShowTip=false})
        if self.select == index then
            G_addSp(cell,ccp(122*i-61.5,50),"ac_jjsjs_selected.png",{anchorCcp=ccp(0.5,0.5)})
        end
    end
end