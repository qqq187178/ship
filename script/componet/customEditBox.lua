customEditBox={}

function customEditBox:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end 

--content:默认显示背景,父容器 textLabel:默认显示文字 editBoxBg:box背景,点击显示 editBoxSize:box大小 priority:优先级 maxLength:文本长度 changeCallback:回调函数,
--需要则返回文本内容 inputFlag:输入类型 inputMode:输入模式 ifNotShowBoxBg:点击是否显示box背景,默认显示
function customEditBox:init(container,textLabel,editBoxBg,editBoxSize,priority,maxLength,changeCallback,inputFlag,inputMode,ifNotShowBoxBg,clickCallback,showLength,position,isChatLook,endCallBack)
    ifNotShowBoxBg=true
	local textValue=textLabel:getString()
	if textValue==nil then
		textValue=""
	end

	local function tthandler()
		
    end
	local showStr
	local lastStr
    local function callBackHandler(fn,eB,str,type)
		if type==0 then  --开始输入
            if showStr then
                showStr=""
            end
            if isChatLook then
            	 eB:setText(G_lastChatInfo)
            end
		elseif type==1 then  --检测文本内容变化
			if str==nil then
				textValue=""
			else
				-- textValue=str
				if G_utfstrlen(tostring(str) or "") > G_utfstrlen(tostring(lastStr) or "") and G_utfstrlen(tostring(str) or "")>maxLength then
					textValue=lastStr or ""
					-- eB:setText(textValue)
				else
					textValue=str
				end
				if changeCallback then
					local txt=changeCallback(fn,eB,str,type, textValue)
					if txt then
						textValue=txt
						eB:setText(textValue)
					end
				end
			end
			if G_utfstrlen(tostring(str) or "") > G_utfstrlen(tostring(lastStr) or "") and G_utfstrlen(tostring(str) or "")>maxLength then
			else
				lastStr=str
			end
            if textValue~="" and inputFlag==CCEditBox.kEditBoxInputFlagPassword then
                local passwordText=string.gsub(textValue,".","●")
                textLabel:setString(passwordText)
                --textLabel:setString("●●●●●●")
            elseif showStr and showStr~="" then
				textLabel:setString(showStr)
			else
                textLabel:setString(textValue)
			end
		elseif type==2 then --检测文本输入结束
			eB:setVisible(false)
			if ifNotShowBoxBg then
				textLabel:setVisible(true)
			end
			if G_utfstrlen(tostring(textValue) or "")>maxLength then
				textValue=lastStr or ""
				eB:setText(textValue)
				textLabel:setString(textValue)
			end
			if showLength then
				if textLabel:getContentSize().width>showLength then
					local textStr=textLabel:getString()
					local strLength=string.len(textStr)
					local strLabel=GetTTFLabel("",textLabel.getFontSize(textLabel))
					for i=15,strLength do
						showStr=string.sub(textStr,1,i).."..."
						textLabel:setString(showStr)
						if textLabel:getContentSize().width>showLength then
							break
						end
					end
				end
			end
			if endCallBack then
				endCallBack()
			end
		end
    end

	container:addChild(textLabel,2)

   local xScale,yScale=G_getEditLabScale()

	local size
	if editBoxSize then
		size=editBoxSize
	else
		size=CCSizeMake(container:getContentSize().width,container:getContentSize().height)
	end
    --size=CCSizeMake(size.width,size.height*yScale)

    local xBox=LuaCCScale9Sprite:createWithSpriteFrameName(editBoxBg,CCRect(20,20,1,1),tthandler)
	if ifNotShowBoxBg then
		xBox:setOpacity(0)
	end
    local editBox=CCEditBox:createForLua(size,xBox,nil,nil,callBackHandler)
	--editBox:setFont(textLabel.getFontName(textLabel),20)
    editBox:setFont(textLabel.getFontName(textLabel),yScale*textLabel.getFontSize(textLabel)/2)
	editBox:setText(textValue)
	editBox:setAnchorPoint(ccp(0,0))
    editBox:setPosition(ccp(0,0))
    if yScale>1 then
        editBox:setPosition(ccp(5,0))
    end
    if position then
    	editBox:setPosition(position)
    end
	if inputFlag then
		editBox:setInputFlag(CCEditBox.kEditBoxInputFlagInitialCapsSentence)
	else
        editBox:setInputFlag(CCEditBox.kEditBoxInputFlagInitialCapsSentence)
	end
	if inputMode then
		editBox:setInputMode(inputMode)
	else
		editBox:setInputMode(editBox.kEditBoxInputModeSingleLine)
	end
	if maxLength then
		editBox:setMaxLength(maxLength)
	end
    editBox:setVisible(false)
    container:addChild(editBox,3)
	
    local function tthandler2()
		local isMoved=false
		if clickCallback~=nil then
			isMoved=clickCallback()
		end
		if isMoved~=true then
	        PlayEffect(audioCfg.mouseClick)
	        editBox:setVisible(true)
			--textValue=textLabel:getString()
            if textLabel:getString()=="" or textLabel:getString()=="0" then 
                textValue=textLabel:getString()
            end
            
            if isChatLook then --self.message 输入自定义的聊天表情时
            	 --textValue=chatDialog.curmessage
            	 textValue=G_lastChatInfo
            end

			editBox:setText(textValue)
			if ifNotShowBoxBg then
				textLabel:setVisible(false)
			end
		end
    end
    local touchRect=LuaCCScale9Sprite:createWithSpriteFrameName(editBoxBg,CCRect(10,10,5,5),tthandler2)
	touchRect:ignoreAnchorPointForPosition(false)
	touchRect:setAnchorPoint(ccp(0,0))
	touchRect:setPosition(ccp(0,0))
	if touchSize then
		touchRect:setContentSize(touchSize)
	else
		touchRect:setContentSize(size)
	end
	touchRect:setIsSallow(false)
    touchRect:setTouchPriority(priority)
    touchRect:setOpacity(0)
    container:addChild(touchRect)
	return editBox,textValue,touchRect
end

function customEditBox:utfstrlen(str)
    local len = #str;
    local left = len;
    local cnt = 0;
    local arr={0,0xc0,0xe0,0xf0,0xf8,0xfc};
    while left ~= 0 do
        local tmp=string.byte(str,-left);
        local i=#arr;
        while arr[i] do
            if tmp>=arr[i] then 
                left=left-i;
                break;
            end
                i=i-1;
        end
		--[[
        if tmp>=192 then
            cnt=cnt+2;
        else
            cnt=cnt+1;
        end
		]]
        cnt=cnt+1;
    end
    return cnt;
end
