-- 杂货铺 串门弹板
acZhpVisitSD=newSmallDialog:new()

function acZhpVisitSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.visitCodeStr = ""
	return nc
end

function acZhpVisitSD:initOtherParams(params)
    if params.visitDesc then
        self.visitDesc = params.visitDesc
    end
end

function acZhpVisitSD:initContent()
    -- 描述
    local descLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-80), getlocal("ac_zhp_lb_inputDesc"), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})
    self.descLb = descLb
    -- 分享码输入部分
    self:addEditBox()

    -- 还是一些描述
    local descBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-205), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-10, 135), {anchorCcp=ccp(0.5, 1), childNum=1})
    local descTitleBg = G_addSp(descBg, ccp(G_getW(descBg)/2, G_getH(descBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    local titleLb = G_addLb(descTitleBg, getCenterPoint(descTitleBg), getlocal("ac_zhpV2_lb_visit"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    
    local descStr = ""
    if self.visitDesc then
        descStr = self.visitDesc
    else
        local appear = acZhpVoApi:getAppear()
        descStr = getlocal("ac_zhpV"..appear.."_lb_inputDesc1")
    end
    local descLb1 = G_addWrapLb(descBg, ccp(G_getW(descBg)/2, 53), descStr, G_getLS(20,16), G_getW(descBg)-20, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center"})
    
    -- 前往按钮
    local function btnHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.visitCodeStr then
            if self.closeCallBack then
                self.closeCallBack(self.visitCodeStr)
            end
            self:close()
        end
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth/2, 60),getlocal("activity_heartOfIron_goto"),"newUI_btn5.png","newUI_btn5.png",btnHandler,{anchorCcp=ccp(0.5, 0.5)})
end

-- 输入框
function acZhpVisitSD:addEditBox()
    local function tthandler()
    
    end
    local function callBackInputHandler(fn,eB,str,type)
       if str~=nil then
           self.visitCodeStr=str
           self.visitCodeStr=G_stringGsub(self.visitCodeStr," ","")
        end            
    end
    local accountBox = G_addScale9Sp(self.bgLayer,ccp(self.dialogWidth/2, self.descLb:getPositionY()-55),"newUI_bkg14.png",CCRect(0,0,0,0),CCSizeMake(300, 40),{anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=1, layerNum=self.layerNum, callFun=tthandler})

    local lbSize=25
    if G_getCurChoseLanguage()=="ru" then
        lbSize=22
    end
    local targetBoxLabel=GetTTFLabel("",lbSize)
    targetBoxLabel:setAnchorPoint(ccp(0,0.5))
    targetBoxLabel:setPosition(ccp(10,accountBox:getContentSize().height/2))
    local customEditAccountBox=customEditBox:new()
    local length=6

    customEditAccountBox:init(accountBox,targetBoxLabel,"inputNameBg.png",nil,-(self.layerNum-1)*20-4,length,callBackInputHandler,nil,nil)
end

function acZhpVisitSD:dispose()
    self.layerNum = nil
    self.descLb = nil
    self.visitCodeStr = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end