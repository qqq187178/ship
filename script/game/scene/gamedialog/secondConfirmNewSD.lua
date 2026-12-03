-- 带勾选框的确认弹板
secondConfirmNewSD=newSmallDialog:new()

function secondConfirmNewSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function secondConfirmNewSD:disposeOther() 
    
end

function secondConfirmNewSD:initContent()
    -- self.dataTb = {
	-- 	contentDes = contentDes, -- 提示内容
	-- 	isCheck = isCheck, -- 带不带勾选框
	-- 	callback1 = callback1, -- 确认回调
	-- 	callback2 = callback2, -- 勾选回调
	-- 	cancelCallback = cancelCallback, -- 取消
    --  nocancel = nocancel, -- 没有取消按钮
	-- }

    local funcBtnY = 50
    local topH = 60

    -- 文字底
    local descBgH = 150
    local descBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-60), "newUI_bkg9.png", CCRect(15, 15, 1, 1), CCSizeMake(self.dialogWidth-10, descBgH), {anchorCcp=ccp(0.5, 1), childNum=1})
    local descLb = G_addWrapLb(descBg, ccp(G_getW(descBg)/2, G_getH(descBg)/2), self.dataTb.contentDes, G_getLS(20,18), G_getW(descBg)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center"})

    -- 勾选框
    local selectSp
    local unSelectSp
    if self.dataTb.isCheck == true then -- 今日不再提示
        local selectSpPosY=funcBtnY*2+25
        local function touch()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end 
            PlayEffect(audioCfg.mouseClick)
            local visibleFlag=selectSp:isVisible()
            selectSp:setVisible(not visibleFlag)
        end
        local selectBg=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2-100, selectSpPosY), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(80, 80), {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, callFun=touch, layerNum=self.layerNum, opacity=0})
        local selectSpX = G_getW(selectBg)/2

        -- 选中
        selectSp=G_addSp(selectBg, ccp(selectSpX,selectBg:getContentSize().height/2), "newUI_select1.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
        -- 未选中
        unSelectSp=G_addSp(selectBg, ccp(selectSpX,selectBg:getContentSize().height/2), "newUI_select2.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        -- 今日不再提示
        local todayLb=G_addWrapLb(selectBg, ccp(selectSpX+G_getW(selectSp)/2+10,selectBg:getContentSize().height/2), getlocal("alienWeapon_not_prompt_day"), G_getLS(20,18), 180, {anchorCcp=ccp(0, 0.5),lbType="center"})
    end

    -- 确定按钮
    local function touchOKFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        if self.dataTb.callback1 then
            self.dataTb.callback1()
        end
        if self.dataTb.isCheck == true then
            local visibleFlag=selectSp:isVisible()
            local flag=0
            if visibleFlag==true then
                flag=1
            else
                flag=0
            end
            if self.dataTb.callback2 then
                self.dataTb.callback2(flag)
            end
        end
        
        self:close()
    end
    local btnStr=getlocal("confirm")

    local okMenuItem, okMenuBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2-140, funcBtnY), btnStr, "newUI_btn5.png", "newUI_btn5.png", touchOKFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3})
    if self.dataTb.nocancel == true then
        okMenuBtn:setPosition(ccp(self.dialogWidth/2,funcBtnY))
    end

    if not nocancel then -- 有取消按钮
        local function touchCancelFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end 
            PlayEffect(audioCfg.mouseClick)
            if self.dataTb.cancelCallback then
                self.dataTb.cancelCallback()
            end
            self:close()
        end
        local cancelBtnStr=getlocal("cancel")
        local cancelMenuItem, cancelMenuBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2+140,funcBtnY), cancelBtnStr, "newUI_btn4.png", "newUI_btn4.png", touchCancelFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=3})
    end
end